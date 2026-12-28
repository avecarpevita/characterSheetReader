"""
research_pipeline.py
Full pipeline:
  Phase 1 — Read .jpg files from Google Drive, transcribe with Gemini,
             write results to a Google Sheet (+ local CSV backup).
  Phase 2 — Read that Google Sheet and create one formatted Google Doc
             per row in the destination Drive folder.
"""

import os
import io
import re
import html
import json
import base64
import time
import pandas as pd
from pathlib import Path
from dotenv import load_dotenv
from google.auth.transport.requests import Request
from google.auth.exceptions import RefreshError
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError
from googleapiclient.http import MediaIoBaseUpload
from google import genai
import PIL.Image
import PIL.ImageOps

# ============================================================
# PATHS  (always resolved relative to this file, so the script
#         works from any working directory)
# ============================================================
SCRIPT_DIR = Path(__file__).parent
ROOT_DIR   = SCRIPT_DIR.parent

ENV_PATH       = ROOT_DIR / '.env'
CREDS_PATH     = ROOT_DIR / 'credentials.json'
TOKEN_PATH     = ROOT_DIR / 'token_rw.json'
OUTPUT_CSV     = SCRIPT_DIR / 'transcribed_forms.csv'

# ============================================================
# CONFIGURATION  — edit these if folder IDs ever change
# ============================================================
SOURCE_FOLDER_ID = '1tAfpYCQXYF8ucE8pie0pgxErqV2jG_yY'   # JPG source
DEST_FOLDER_ID   = '1BQEFozPe0Fw560mqRcyxm7jvfQV-0XW_'   # Docs + Sheet destination
SHEET_NAME       = 'Research Form Transcriptions'
GEMINI_MODEL     = 'gemini-3.8-flash'

RESEARCH_TAB   = 'Research'
INFLUENCE_TAB  = 'Influence Actions'
INFLUENCE_CSV  = SCRIPT_DIR / 'transcribed_influence_actions.csv'

# Research form fields
FIELDS = [
    "Lead Researcher Player Name",
    "Character Name",
    "Assistants (Characters)",
    "Library or Research Object Used",
    "Lores Applied to this topic",
    "Research Question, Notes and Additional Information Here",
]

# Influence action fields (up to 4 actions per image; each becomes its own row + doc)
INFLUENCE_FIELDS = [
    "Player Name",
    "Character Name",
    "Action (Influence Type: Action)",
    "Details",
    "Story Staff",
]
MAX_INFLUENCE_ACTIONS = 4

SCOPES = [
    'https://www.googleapis.com/auth/spreadsheets',
    'https://www.googleapis.com/auth/documents',
    'https://www.googleapis.com/auth/drive',
]

# ============================================================
# HELPERS
# ============================================================

def banner(title: str):
    """Prints a clearly visible section header."""
    width = 60
    print()
    print("=" * width)
    print(f"  {title}")
    print("=" * width)


def progress(current: int, total: int, label: str):
    """Prints a [n/total] progress line."""
    pct = int(current / total * 100)
    print(f"\n  [{current}/{total}]  ({pct}%)  {label}")


# ============================================================
# AUTHENTICATION
# ============================================================

def get_services():
    """
    Runs the OAuth flow (opening a browser the first time) and returns
    authenticated (drive_service, sheets_service, docs_service).
    The token is cached in token_rw.json for future runs.
    """
    print("  Checking for cached credentials ...")
    creds = None
    if TOKEN_PATH.exists():
        creds = Credentials.from_authorized_user_file(str(TOKEN_PATH), SCOPES)
        print(f"  Found cached token: {TOKEN_PATH}")

    if not creds or not creds.valid:
        if creds and creds.expired and creds.refresh_token:
            print("  Token expired — refreshing automatically ...")
            try:
                creds.refresh(Request())
                print("  Token refreshed OK.")
            except RefreshError as e:
                print(f"  Refresh failed ({e}) — token revoked/expired; re-authorizing ...")
                creds = None
        if not creds or not creds.valid:
            print("  No valid token found — opening browser for authorization ...")
            if not CREDS_PATH.exists():
                raise FileNotFoundError(
                    f"\nMissing credentials.json\nExpected at: {CREDS_PATH}"
                )
            flow = InstalledAppFlow.from_client_secrets_file(str(CREDS_PATH), SCOPES)
            creds = flow.run_local_server(port=0)
            print("  Authorization granted.")

        with open(TOKEN_PATH, 'w') as fh:
            fh.write(creds.to_json())
        print(f"  Token saved to: {TOKEN_PATH}")

    drive_service  = build('drive',  'v3', credentials=creds)
    sheets_service = build('sheets', 'v4', credentials=creds)
    docs_service   = build('docs',   'v1', credentials=creds)
    print("  Google services initialized (Drive, Sheets, Docs).")
    return drive_service, sheets_service, docs_service


# ============================================================
# PHASE 1 HELPERS — Transcription
# ============================================================

def list_jpg_files(drive_service) -> list:
    """Returns all .jpg files in SOURCE_FOLDER_ID, sorted by name."""
    print(f"  Querying Drive folder: {SOURCE_FOLDER_ID} ...")
    query = (
        f"'{SOURCE_FOLDER_ID}' in parents"
        " and mimeType='image/jpeg'"
        " and trashed=false"
    )
    results = drive_service.files().list(
        q=query, fields="files(id, name)", orderBy="name"
    ).execute()
    files = results.get('files', [])
    print(f"  Found {len(files)} .jpg file(s).")
    return files


def download_file(drive_service, file_id: str, file_name: str) -> Path:
    """Downloads a Drive file to a local temp path and returns the Path."""
    print(f"    Downloading {file_name} from Drive ...")
    request = drive_service.files().get_media(fileId=file_id)
    fh = io.BytesIO()
    from googleapiclient.http import MediaIoBaseDownload
    downloader = MediaIoBaseDownload(fh, request)
    done = False
    while not done:
        status, done = downloader.next_chunk()
    fh.seek(0)
    local_path = SCRIPT_DIR / file_name
    local_path.write_bytes(fh.read())
    size_kb = local_path.stat().st_size // 1024
    print(f"    Download complete ({size_kb} KB).")
    return local_path


def transcribe_image(gemini_client, image_path: Path) -> dict:
    """
    Sends the image to Gemini, which first classifies the form and then
    extracts its fields.  Returns a dict shaped like:
        {
          "form_type": "Research" | "Influence" | "Unknown",
          "research": { <FIELDS> },
          "influence_actions": [ { <INFLUENCE_FIELDS> }, ... ]   # 0-4 entries
        }
    Raises an exception if the response cannot be parsed as JSON.
    """
    print(f"    Sending to Gemini ({GEMINI_MODEL}) for transcription ...")
    schema = {
        "form_type": "Research | Influence | Unknown",
        "research": {f: "" for f in FIELDS},
        "influence_actions": [{f: "" for f in INFLUENCE_FIELDS}],
    }
    prompt = (
        "Analyze this handwritten form image.\n"
        "Return ONLY a valid JSON object — no markdown, no code fences, no explanation.\n"
        'If a field is empty or unreadable, use an empty string "".\n\n'
        "Step 1 — Determine the form type:\n"
        '  - "Research": a research log with a lead researcher, assistants, lores, '
        "and a research question / notes box.\n"
        '  - "Influence": an influence spends log containing up to '
        f"{MAX_INFLUENCE_ACTIONS} separate influence action blocks.\n"
        '  - "Unknown": anything else.\n\n'
        "Step 2 — Extract fields:\n"
        '  - For "Research", fill the "research" object and set "influence_actions" to [].\n'
        '  - For "Influence", set "research" to {} and add ONE object to '
        '"influence_actions" for EACH filled-in action block, in order from top to '
        "bottom. Skip completely blank blocks.\n"
        '    * "Action (Influence Type: Action)" is the box with that title.\n'
        '    * "Details" is the large box labelled Details in its top-left corner.\n'
        '    * "Story Staff" is the box with "Story Staff:" on its left.\n\n'
        f"JSON schema (use these exact keys):\n{json.dumps(schema, indent=2)}"
    )

    img = PIL.Image.open(image_path)
    response = gemini_client.models.generate_content(
        model=GEMINI_MODEL,
        contents=[prompt, img]
    )

    text = response.text.strip()

    # Strip any accidental markdown code fences
    if text.startswith("```"):
        lines = text.splitlines()
        inner = [ln for ln in lines if not ln.startswith("```")]
        text = "\n".join(inner).strip()

    data = json.loads(text)

    # Normalise the result
    form_type = str(data.get("form_type", "Unknown")).strip().title()
    research  = data.get("research") or {}
    actions   = data.get("influence_actions") or []
    actions   = [
        a for a in actions
        if isinstance(a, dict) and any(str(a.get(f, "")).strip() for f in INFLUENCE_FIELDS)
    ][:MAX_INFLUENCE_ACTIONS]

    if form_type == "Influence":
        print(f"    Transcription OK — Influence form with {len(actions)} action(s).")
    elif form_type == "Research":
        print(f"    Transcription OK — Research form.")
    else:
        print(f"    Transcription returned form type '{form_type}'.")
    return {"form_type": form_type, "research": research, "influence_actions": actions}


def find_or_create_sheet(sheets_service, drive_service) -> str:
    """
    Looks for an existing sheet named SHEET_NAME in DEST_FOLDER_ID.
    Creates one if not found.  Returns the spreadsheet ID.
    """
    print(f"  Looking for existing sheet '{SHEET_NAME}' in destination folder ...")
    query = (
        f"'{DEST_FOLDER_ID}' in parents"
        f" and mimeType='application/vnd.google-apps.spreadsheet'"
        f" and name='{SHEET_NAME}'"
        f" and trashed=false"
    )
    results = drive_service.files().list(
        q=query, fields="files(id, name)"
    ).execute()
    files = results.get('files', [])

    if files:
        sheet_id = files[0]['id']
        print(f"  Found existing sheet (ID: {sheet_id}) — will overwrite data.")
        return sheet_id

    print(f"  Sheet not found — creating '{SHEET_NAME}' ...")
    metadata = {
        'name': SHEET_NAME,
        'mimeType': 'application/vnd.google-apps.spreadsheet',
        'parents': [DEST_FOLDER_ID]
    }
    file = drive_service.files().create(body=metadata, fields='id').execute()
    sheet_id = file.get('id')
    print(f"  Created new sheet (ID: {sheet_id}).")
    return sheet_id


def ensure_tabs(sheets_service, sheet_id: str):
    """
    Makes sure the Research and Influence Actions tabs exist.
    A legacy 'Sheet1' tab is renamed to the Research tab.
    """
    meta = sheets_service.spreadsheets().get(spreadsheetId=sheet_id).execute()
    tabs = {s['properties']['title']: s['properties']['sheetId'] for s in meta['sheets']}
    requests = []
    if RESEARCH_TAB not in tabs:
        if 'Sheet1' in tabs:
            print(f"  Renaming tab 'Sheet1' -> '{RESEARCH_TAB}' ...")
            requests.append({'updateSheetProperties': {
                'properties': {'sheetId': tabs['Sheet1'], 'title': RESEARCH_TAB},
                'fields': 'title'
            }})
        else:
            print(f"  Adding tab '{RESEARCH_TAB}' ...")
            requests.append({'addSheet': {'properties': {'title': RESEARCH_TAB}}})
    if INFLUENCE_TAB not in tabs:
        print(f"  Adding tab '{INFLUENCE_TAB}' ...")
        requests.append({'addSheet': {'properties': {'title': INFLUENCE_TAB}}})
    if requests:
        sheets_service.spreadsheets().batchUpdate(
            spreadsheetId=sheet_id, body={'requests': requests}
        ).execute()


def write_to_sheet(sheets_service, sheet_id: str, tab: str,
                   headers: list, data_rows: list):
    """Clears the given tab and writes a header row followed by all data rows."""
    values = [headers] + [[row.get(h, '') for h in headers] for row in data_rows]
    print(f"  Clearing existing content in tab '{tab}' ...")
    sheets_service.spreadsheets().values().clear(
        spreadsheetId=sheet_id, range=f"'{tab}'"
    ).execute()
    print(f"  Writing {len(data_rows)} data rows (+1 header row) to '{tab}' ...")
    sheets_service.spreadsheets().values().update(
        spreadsheetId=sheet_id,
        range=f"'{tab}'!A1",
        valueInputOption='RAW',
        body={'values': values}
    ).execute()
    print(f"  Tab '{tab}' updated successfully.")


# ============================================================
# PHASE 2 HELPERS — Doc generation
# ============================================================

def get_sheet_data(sheets_service, sheet_id: str, tab: str) -> list:
    """Returns all rows (header + data) from the given tab of the sheet."""
    print(f"  Reading sheet data (ID: {sheet_id}, tab: '{tab}') ...")
    result = sheets_service.spreadsheets().values().get(
        spreadsheetId=sheet_id, range=f"'{tab}'"
    ).execute()
    rows = result.get('values', [])
    print(f"  Read {max(0, len(rows)-1)} data row(s) from tab '{tab}'.")
    return rows


def build_doc_title(headers: list, row: list, i: int, kind: str) -> str:
    """
    Builds a doc title of the form type plus character name, e.g.
        'Research -- Alice'
        'Influence -- Bob'
    """
    lower = [str(h).lower().strip() for h in headers]

    def col(name):
        idx = next((j for j, h in enumerate(lower) if name in h), -1)
        return str(row[idx]).strip() if 0 <= idx < len(row) else ""

    form = 'Influence' if kind == 'influence' else 'Research'
    char = col('character name') or 'Unknown Character'
    return f"{form} -- {char}"


def image_to_base64(drive_service, file_id: str, file_name: str,
                    max_px: int = 1600) -> str:
    """
    Downloads the source image from Drive, downsizes it (keeps docs small but
    still readable) and returns it as a base64-encoded JPEG string.
    """
    local_path = download_file(drive_service, file_id, file_name)
    try:
        with PIL.Image.open(local_path) as img:
            img = PIL.ImageOps.exif_transpose(img)   # honour phone rotation
            img.thumbnail((max_px, max_px))
            buf = io.BytesIO()
            img.convert('RGB').save(buf, 'JPEG', quality=85)
    finally:
        if local_path.exists():
            local_path.unlink()
    return base64.b64encode(buf.getvalue()).decode('ascii')


def build_doc_html(doc_title: str, headers: list, row: list,
                   image_b64: str = None) -> str:
    """
    Builds the HTML for a doc: a title, a 2-column table (Field | Value) and
    the original image embedded directly (not linked).
    """
    esc = lambda s: html.escape(str(s)).replace('\n', '<br>')
    table_rows = "".join(
        f"<tr><td style='width:30%'><b>{esc(h)}</b></td>"
        f"<td>{esc(row[i]) if i < len(row) else ''}</td></tr>"
        for i, h in enumerate(headers)
    )
    image_html = (
        "<p><b>Original Image:</b></p>"
        f"<p><img src='data:image/jpeg;base64,{image_b64}' width='600'></p>"
        if image_b64 else ""
    )
    return (
        "<html><head><meta charset='utf-8'></head><body>"
        f"<h1>{esc(doc_title)}</h1>"
        "<table border='1' cellpadding='4' style='border-collapse:collapse;width:100%'>"
        f"{table_rows}</table>"
        f"{image_html}"
        "</body></html>"
    )


def create_doc_from_html(drive_service, title: str, page_html: str) -> str:
    """
    Uploads the HTML to DEST_FOLDER_ID, converting it to a Google Doc.
    Embedded images become real images inside the doc.  Returns the doc ID.
    """
    print(f"    Creating Google Doc: '{title}' ...")
    metadata = {
        'name': title,
        'mimeType': 'application/vnd.google-apps.document',
        'parents': [DEST_FOLDER_ID]
    }
    media = MediaIoBaseUpload(io.BytesIO(page_html.encode('utf-8')),
                              mimetype='text/html', resumable=True)
    file = drive_service.files().create(
        body=metadata, media_body=media, fields='id'
    ).execute()
    doc_id = file.get('id')
    print(f"    Doc created (ID: {doc_id}).")
    return doc_id


def generate_docs(drive_service, sheets_service, sheet_id: str,
                  tab: str, kind: str, file_ids: dict, image_cache: dict) -> tuple:
    """
    Creates one Google Doc per data row in the tab, with the original image
    embedded.  file_ids maps source file name -> Drive file ID; image_cache
    stores already-prepared images so a scan with 4 influence actions is only
    downloaded once.  Returns (total, errors).
    """
    all_rows = get_sheet_data(sheets_service, sheet_id, tab)
    if len(all_rows) < 2:
        print(f"  No data rows in '{tab}' — nothing to create.")
        return 0, []

    headers, rows = all_rows[0], all_rows[1:]
    lower = [str(h).lower().strip() for h in headers]
    src_idx = lower.index('source file') if 'source file' in lower else -1
    total = len(rows)
    print(f"  Will create {total} Google Doc(s) from '{tab}'.")
    errors = []
    for i, row in enumerate(rows, start=1):
        doc_title = build_doc_title(headers, row, i, kind)
        progress(i, total, doc_title)
        try:
            src_name = row[src_idx] if 0 <= src_idx < len(row) else ''
            src_id   = file_ids.get(src_name)
            if not src_id:
                raise ValueError(f"Source image '{src_name}' not found in Drive folder")
            if src_name not in image_cache:
                image_cache[src_name] = image_to_base64(drive_service, src_id, src_name)

            page_html = build_doc_html(doc_title, headers, row, image_cache[src_name])
            doc_id = create_doc_from_html(drive_service, doc_title, page_html)
            print(f"  ✓  https://docs.google.com/document/d/{doc_id}")
        except (HttpError, Exception) as exc:
            print(f"  ✗  Error creating doc for '{doc_title}': {exc}")
            errors.append(doc_title)
    return total, errors


# ============================================================
# MAIN
# ============================================================

def main():
    t_start = time.time()

    # --- Load API key ---
    load_dotenv(dotenv_path=ENV_PATH)
    GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
    if not GEMINI_API_KEY:
        print("ERROR: GEMINI_API_KEY not found in .env file.")
        return
    gemini_client = genai.Client(api_key=GEMINI_API_KEY)

    # --------------------------------------------------------
    # AUTH
    # --------------------------------------------------------
    banner("AUTHENTICATION")
    drive_service, sheets_service, docs_service = get_services()

    # --------------------------------------------------------
    # PHASE 1 — TRANSCRIPTION
    # --------------------------------------------------------
    banner("PHASE 1 OF 2 — TRANSCRIBING JPG FILES")

    jpg_files = list_jpg_files(drive_service)
    if not jpg_files:
        print("  No .jpg files found in the source folder. Exiting.")
        return

    total_files = len(jpg_files)
    research_rows  = []   # one dict per research form
    influence_rows = []   # one dict per influence ACTION (up to 4 per image)
    p1_errors = []

    for i, item in enumerate(jpg_files, start=1):
        file_id   = item['id']
        file_name = item['name']
        progress(i, total_files, file_name)

        local_path = None
        try:
            local_path = download_file(drive_service, file_id, file_name)
            result = transcribe_image(gemini_client, local_path)
            form_type = result['form_type']

            if form_type == 'Research':
                row = {'Source File': file_name}
                row.update({f: str(result['research'].get(f, '')) for f in FIELDS})
                research_rows.append(row)
                print(f"  ✓  {file_name}  (Research)")

            elif form_type == 'Influence':
                actions = result['influence_actions']
                if not actions:
                    raise ValueError("Influence form detected but no actions were found")
                for n, action in enumerate(actions, start=1):
                    row = {'Source File': file_name, 'Action #': n}
                    row.update({f: str(action.get(f, '')) for f in INFLUENCE_FIELDS})
                    influence_rows.append(row)
                    print(f"      Action {n}: {row['Player Name']} / "
                          f"{row['Character Name']} — {row['Action (Influence Type: Action)']}")
                print(f"  ✓  {file_name}  (Influence, {len(actions)} action(s))")

            else:
                raise ValueError(f"Unrecognised form type '{form_type}'")

        except Exception as exc:
            print(f"  ✗  {file_name} — ERROR: {exc}")
            p1_errors.append(file_name)
        finally:
            if local_path and local_path.exists():
                local_path.unlink()

    if not research_rows and not influence_rows:
        print("\n  No data was successfully extracted. Stopping.")
        return

    research_headers  = ['Source File'] + FIELDS
    influence_headers = ['Source File', 'Action #'] + INFLUENCE_FIELDS

    # Write CSV backups
    print(f"\n  Saving CSV backups ...")
    pd.DataFrame(research_rows, columns=research_headers).to_csv(OUTPUT_CSV, index=False)
    print(f"  CSV saved: {OUTPUT_CSV}")
    pd.DataFrame(influence_rows, columns=influence_headers).to_csv(INFLUENCE_CSV, index=False)
    print(f"  CSV saved: {INFLUENCE_CSV}")

    # Write to Google Sheet (one tab per form type)
    sheet_id = find_or_create_sheet(sheets_service, drive_service)
    ensure_tabs(sheets_service, sheet_id)
    write_to_sheet(sheets_service, sheet_id, RESEARCH_TAB,  research_headers,  research_rows)
    write_to_sheet(sheets_service, sheet_id, INFLUENCE_TAB, influence_headers, influence_rows)

    sheet_url = f"https://docs.google.com/spreadsheets/d/{sheet_id}"
    files_ok = total_files - len(p1_errors)
    print(f"\n  Phase 1 complete.")
    print(f"  Transcribed      : {files_ok}/{total_files} files")
    print(f"  Research forms   : {len(research_rows)}")
    print(f"  Influence actions: {len(influence_rows)}")
    if p1_errors:
        print(f"  Skipped          : {len(p1_errors)} — {', '.join(p1_errors)}")
    print(f"  Google Sheet     : {sheet_url}")

    # --------------------------------------------------------
    # PHASE 2 — DOC GENERATION (one doc per research form,
    #           one doc per influence action)
    # --------------------------------------------------------
    banner("PHASE 2 OF 2 — CREATING GOOGLE DOCS")
    file_ids = {f['name']: f['id'] for f in jpg_files}
    image_cache = {}

    print("\n  -- Research forms --")
    r_total, r_errors = generate_docs(drive_service, sheets_service, sheet_id,
                                      RESEARCH_TAB, 'research', file_ids, image_cache)
    print("\n  -- Influence actions --")
    i_total, i_errors = generate_docs(drive_service, sheets_service, sheet_id,
                                      INFLUENCE_TAB, 'influence', file_ids, image_cache)
    p2_errors = r_errors + i_errors

    # --------------------------------------------------------
    # FINAL SUMMARY
    # --------------------------------------------------------
    elapsed = int(time.time() - t_start)
    minutes, seconds = divmod(elapsed, 60)

    banner("PIPELINE COMPLETE")
    print(f"  Total time       : {minutes}m {seconds}s")
    print()
    print(f"  Phase 1 — Transcription")
    print(f"    Files processed : {files_ok}/{total_files}")
    print(f"    Research forms  : {len(research_rows)}")
    print(f"    Influence acts  : {len(influence_rows)}")
    if p1_errors:
        print(f"    Errors          : {len(p1_errors)} — {', '.join(p1_errors)}")
    print(f"    CSV backups     : {OUTPUT_CSV}")
    print(f"                      {INFLUENCE_CSV}")
    print(f"    Google Sheet    : {sheet_url}")
    print()
    print(f"  Phase 2 — Docs")
    print(f"    Research docs   : {r_total - len(r_errors)}/{r_total}")
    print(f"    Influence docs  : {i_total - len(i_errors)}/{i_total}")
    if p2_errors:
        print(f"    Errors          : {len(p2_errors)} — {', '.join(p2_errors)}")
    print(f"    Destination     : https://drive.google.com/drive/folders/{DEST_FOLDER_ID}")
    print()


if __name__ == '__main__':
    main()
