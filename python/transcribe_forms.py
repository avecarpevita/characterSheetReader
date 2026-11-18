import os
import io
import json
import pandas as pd
from pathlib import Path
from dotenv import load_dotenv
from google.auth.transport.requests import Request
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow
from googleapiclient.discovery import build
from googleapiclient.http import MediaIoBaseDownload
from google import genai
import PIL.Image

# ---------------------------------------------------------------------------
# Paths — always resolved relative to this script's location so the script
# works correctly regardless of which directory it is launched from.
# ---------------------------------------------------------------------------
SCRIPT_DIR = Path(__file__).parent
ROOT_DIR   = SCRIPT_DIR.parent

ENV_PATH       = ROOT_DIR / '.env'
CREDS_PATH     = ROOT_DIR / 'credentials.json'
TOKEN_PATH     = ROOT_DIR / 'token_rw.json'
OUTPUT_CSV     = SCRIPT_DIR / 'transcribed_forms.csv'
SHEET_ID_FILE  = SCRIPT_DIR / 'transcribed_sheet_id.txt'

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
load_dotenv(dotenv_path=ENV_PATH)
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")

if not GEMINI_API_KEY:
    print("ERROR: GEMINI_API_KEY not found in .env file. Please add it.")
    exit(1)

# New google-genai SDK client
gemini_client = genai.Client(api_key=GEMINI_API_KEY)

SCOPES = [
    'https://www.googleapis.com/auth/spreadsheets',
    'https://www.googleapis.com/auth/documents',
    'https://www.googleapis.com/auth/drive'
]

SOURCE_FOLDER_ID = '1yICyFUm5G4p4ppbBejMppi4Sh2RVDQKk'
DEST_FOLDER_ID   = '1zYS5g6dnmd_ZRN0rOWjfyS34wdUuNF8b'
SHEET_NAME       = 'Research Form Transcriptions'

FIELDS = [
    "Lead Researcher Player Name",
    "Character Name",
    "Assistants (Characters)",
    "Library or Research Object Used",
    "Lores Applied to this topic",
    "Research Question, Notes and Additional Information Here"
]


# ---------------------------------------------------------------------------
# Google Auth
# ---------------------------------------------------------------------------
def get_services():
    """Authenticates and returns (drive_service, sheets_service)."""
    creds = None
    if TOKEN_PATH.exists():
        creds = Credentials.from_authorized_user_file(str(TOKEN_PATH), SCOPES)
    if not creds or not creds.valid:
        if creds and creds.expired and creds.refresh_token:
            creds.refresh(Request())
        else:
            if not CREDS_PATH.exists():
                raise FileNotFoundError(
                    f"Missing credentials.json — expected at: {CREDS_PATH}"
                )
            flow = InstalledAppFlow.from_client_secrets_file(str(CREDS_PATH), SCOPES)
            creds = flow.run_local_server(port=0)
        with open(TOKEN_PATH, 'w') as token:
            token.write(creds.to_json())

    drive_service  = build('drive',  'v3', credentials=creds)
    sheets_service = build('sheets', 'v4', credentials=creds)
    return drive_service, sheets_service


# ---------------------------------------------------------------------------
# Drive helpers
# ---------------------------------------------------------------------------
def download_file(drive_service, file_id, file_name):
    """Downloads a Drive file to a local temp path and returns that Path."""
    request = drive_service.files().get_media(fileId=file_id)
    fh = io.BytesIO()
    downloader = MediaIoBaseDownload(fh, request)
    done = False
    while not done:
        _, done = downloader.next_chunk()
    fh.seek(0)
    local_path = SCRIPT_DIR / file_name
    local_path.write_bytes(fh.read())
    return local_path


# ---------------------------------------------------------------------------
# Gemini transcription (new google-genai SDK)
# ---------------------------------------------------------------------------
def transcribe_image(image_path: Path) -> dict:
    """
    Passes the image to Gemini and extracts the form fields as a dict.
    Raises an exception if parsing fails so the caller can skip the file.
    """
    prompt = (
        "Analyze this handwritten form image and extract the following fields.\n"
        "Return ONLY a valid JSON object — no markdown, no code fences.\n"
        "If a field is empty or unreadable use an empty string \"\".\n\n"
        f"Required JSON keys:\n{json.dumps(FIELDS, indent=2)}"
    )

    img = PIL.Image.open(image_path)
    response = gemini_client.models.generate_content(
        model='gemini-3.8-flash',
        contents=[prompt, img]
    )

    text = response.text.strip()

    # Strip any accidental markdown code fences
    if text.startswith("```"):
        lines = text.splitlines()
        # Remove opening fence line and closing fence line
        inner = [l for l in lines if not l.startswith("```")]
        text = "\n".join(inner).strip()

    return json.loads(text)


# ---------------------------------------------------------------------------
# Google Sheets helpers
# ---------------------------------------------------------------------------
def find_or_create_sheet(sheets_service, drive_service) -> str:
    """
    Finds the output spreadsheet in DEST_FOLDER_ID by name, or creates it.
    Returns the spreadsheet ID.
    """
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
        print(f"  Found existing sheet '{SHEET_NAME}' (ID: {sheet_id})")
        return sheet_id

    # Create a new spreadsheet in the destination folder
    metadata = {
        'name': SHEET_NAME,
        'mimeType': 'application/vnd.google-apps.spreadsheet',
        'parents': [DEST_FOLDER_ID]
    }
    file = drive_service.files().create(body=metadata, fields='id').execute()
    sheet_id = file.get('id')
    print(f"  Created new sheet '{SHEET_NAME}' (ID: {sheet_id})")
    return sheet_id


def write_to_sheet(sheets_service, sheet_id: str, data_rows: list):
    """Clears the sheet and writes headers + all data rows."""
    headers = ['Source File'] + FIELDS
    values = [headers] + [
        [row.get('Source File', '')] + [row.get(f, '') for f in FIELDS]
        for row in data_rows
    ]

    # Clear first, then write
    sheets_service.spreadsheets().values().clear(
        spreadsheetId=sheet_id, range='Sheet1'
    ).execute()
    sheets_service.spreadsheets().values().update(
        spreadsheetId=sheet_id,
        range='Sheet1!A1',
        valueInputOption='RAW',
        body={'values': values}
    ).execute()
    print(f"  Wrote {len(data_rows)} data rows (+1 header) to the sheet.")


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
def main():
    print("Authenticating with Google...")
    drive_service, sheets_service = get_services()

    print(f"\nSearching for .jpg files in source folder: {SOURCE_FOLDER_ID} ...")
    query = (
        f"'{SOURCE_FOLDER_ID}' in parents"
        " and mimeType='image/jpeg'"
        " and trashed=false"
    )
    results = drive_service.files().list(
        q=query, fields="files(id, name)", orderBy="name"
    ).execute()
    items = results.get('files', [])

    if not items:
        print("No .jpg files found in the source folder.")
        return

    print(f"Found {len(items)} file(s). Starting transcription...\n")
    extracted_data = []
    errors = []

    for i, item in enumerate(items):
        file_id   = item['id']
        file_name = item['name']
        print(f"[{i+1}/{len(items)}] {file_name}")
        local_path = None
        try:
            local_path = download_file(drive_service, file_id, file_name)
            data = transcribe_image(local_path)
            data['Source File'] = file_name
            extracted_data.append(data)
            print(f"  ✓ Extracted fields OK")
        except Exception as e:
            print(f"  ✗ Error: {e}")
            errors.append(file_name)
        finally:
            if local_path and local_path.exists():
                local_path.unlink()

    if not extracted_data:
        print("\nNo data was successfully extracted.")
        return

    # --- CSV backup ---
    df = pd.DataFrame(extracted_data)
    ordered_cols = ['Source File'] + [c for c in FIELDS if c in df.columns]
    df = df[[c for c in ordered_cols if c in df.columns]]
    df.to_csv(OUTPUT_CSV, index=False)
    print(f"\nCSV backup saved: {OUTPUT_CSV}")

    # --- Google Sheet ---
    print("\nWriting results to Google Sheet...")
    sheet_id = find_or_create_sheet(sheets_service, drive_service)
    write_to_sheet(sheets_service, sheet_id, extracted_data)

    # Save sheet ID so sheet_to_docs.py can pick it up automatically
    SHEET_ID_FILE.write_text(sheet_id)
    print(f"Sheet ID saved to: {SHEET_ID_FILE}")

    print(f"\n{'='*60}")
    print(f"Done!  Transcribed {len(extracted_data)}/{len(items)} forms.")
    if errors:
        print(f"Skipped ({len(errors)} errors): {', '.join(errors)}")
    print(f"Google Sheet: https://docs.google.com/spreadsheets/d/{sheet_id}")
    print(f"{'='*60}")


if __name__ == '__main__':
    main()
