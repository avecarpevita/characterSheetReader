import os
from pathlib import Path
from google.auth.transport.requests import Request
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError

# ---------------------------------------------------------------------------
# Paths — always resolved relative to this script's location
# ---------------------------------------------------------------------------
SCRIPT_DIR    = Path(__file__).parent
ROOT_DIR      = SCRIPT_DIR.parent

CREDS_PATH    = ROOT_DIR / 'credentials.json'
TOKEN_PATH    = ROOT_DIR / 'token_rw.json'
SHEET_ID_FILE = SCRIPT_DIR / 'transcribed_sheet_id.txt'

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
SCOPES = [
    'https://www.googleapis.com/auth/spreadsheets.readonly',
    'https://www.googleapis.com/auth/documents',
    'https://www.googleapis.com/auth/drive'
]

DEST_FOLDER_ID = '1zYS5g6dnmd_ZRN0rOWjfyS34wdUuNF8b'


# ---------------------------------------------------------------------------
# Google Auth
# ---------------------------------------------------------------------------
def get_services():
    """Authenticates and returns (sheets_service, docs_service, drive_service)."""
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

    sheets_service = build('sheets', 'v4', credentials=creds)
    docs_service   = build('docs',   'v1', credentials=creds)
    drive_service  = build('drive',  'v3', credentials=creds)
    return sheets_service, docs_service, drive_service


# ---------------------------------------------------------------------------
# Sheet reading
# ---------------------------------------------------------------------------
def get_sheet_id() -> str:
    """
    Reads the Google Sheet ID written by transcribe_forms.py.
    Raises a clear error if it hasn't been run yet.
    """
    if not SHEET_ID_FILE.exists():
        raise FileNotFoundError(
            f"Sheet ID file not found at:\n  {SHEET_ID_FILE}\n\n"
            "Please run transcribe_forms.py first so it can create the "
            "spreadsheet and record its ID."
        )
    return SHEET_ID_FILE.read_text().strip()


def get_sheet_data(sheets_service, spreadsheet_id: str) -> list:
    """Returns all rows (including header) from the first tab."""
    meta = sheets_service.spreadsheets().get(
        spreadsheetId=spreadsheet_id
    ).execute()
    first_tab = meta['sheets'][0]['properties']['title']
    result = sheets_service.spreadsheets().values().get(
        spreadsheetId=spreadsheet_id, range=first_tab
    ).execute()
    return result.get('values', [])


# ---------------------------------------------------------------------------
# Doc creation
# ---------------------------------------------------------------------------
def create_doc(docs_service, drive_service, title: str, folder_id: str) -> str:
    """Creates a Google Doc directly in the given Drive folder. Returns doc ID."""
    metadata = {
        'name': title,
        'mimeType': 'application/vnd.google-apps.document',
        'parents': [folder_id]
    }
    file = drive_service.files().create(body=metadata, fields='id').execute()
    return file.get('id')


def populate_doc(docs_service, document_id: str, doc_title: str,
                 headers: list, row: list):
    """
    Inserts a bold title followed by a 2-column table (Field | Value)
    into the Google Doc.
    """
    title_text = f"{doc_title}\n"
    num_rows = len(headers)

    # Step 1 — insert title text + blank table structure
    requests_1 = [
        {
            'insertText': {
                'location': {'index': 1},
                'text': title_text
            }
        },
        {
            'insertTable': {
                'rows': num_rows,
                'columns': 2,
                'location': {'index': 1 + len(title_text)}
            }
        }
    ]
    docs_service.documents().batchUpdate(
        documentId=document_id, body={'requests': requests_1}
    ).execute()

    # Step 2 — read back the doc to get exact cell indices
    doc = docs_service.documents().get(documentId=document_id).execute()
    table_element = None
    for element in doc.get('body', {}).get('content', []):
        if 'table' in element:
            table_element = element['table']
            break

    if not table_element:
        print(f"  Warning: table not found in '{doc_title}', skipping cell fill.")
        return

    # Step 3 — fill cells (iterate in reverse to keep indices stable)
    requests_2 = []
    for r_idx in range(num_rows - 1, -1, -1):
        header_name = str(headers[r_idx]) if r_idx < len(headers) else ""
        cell_value  = str(row[r_idx])    if r_idx < len(row)     else ""
        table_row   = table_element['tableRows'][r_idx]

        # Value cell (column 1)
        col1_cell = table_row['tableCells'][1]
        if cell_value:
            requests_2.append({
                'insertText': {
                    'location': {'index': col1_cell['startIndex'] + 1},
                    'text': cell_value
                }
            })

        # Header cell (column 0, bold)
        col0_cell = table_row['tableCells'][0]
        if header_name:
            requests_2.append({
                'insertText': {
                    'location': {'index': col0_cell['startIndex'] + 1},
                    'text': header_name
                }
            })
            requests_2.append({
                'updateTextStyle': {
                    'range': {
                        'startIndex': col0_cell['startIndex'] + 1,
                        'endIndex':   col0_cell['startIndex'] + 1 + len(header_name)
                    },
                    'textStyle': {'bold': True},
                    'fields': 'bold'
                }
            })

    if requests_2:
        docs_service.documents().batchUpdate(
            documentId=document_id, body={'requests': requests_2}
        ).execute()


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
def main():
    print("Authenticating with Google...")
    sheets_service, docs_service, drive_service = get_services()

    sheet_id = get_sheet_id()
    print(f"\nReading data from Google Sheet: {sheet_id} ...")
    values = get_sheet_data(sheets_service, sheet_id)

    if not values:
        print("No data found in the spreadsheet.")
        return

    headers = values[0]
    rows    = values[1:]
    print(f"Found {len(rows)} row(s) to process.\n")

    # Locate columns used for naming the docs
    lower_headers   = [str(h).lower().strip() for h in headers]
    source_file_idx = next((i for i, h in enumerate(lower_headers) if 'source file' in h), -1)
    char_name_idx   = next((i for i, h in enumerate(lower_headers) if 'character name' in h), -1)

    errors = []
    for i, row in enumerate(rows):
        # Build a readable doc title
        source_raw = (
            row[source_file_idx]
            if source_file_idx != -1 and source_file_idx < len(row)
            else f"Row {i + 2}"
        )
        source = source_raw.rsplit('.', 1)[0]  # strip extension
        char = (
            row[char_name_idx]
            if char_name_idx != -1 and char_name_idx < len(row)
            else ""
        )
        doc_title = f"{source} -- {char}".strip(" -- ") if char else source
        if not doc_title:
            doc_title = f"Research Form Row {i + 2}"

        print(f"[{i+1}/{len(rows)}] Creating: '{doc_title}'")
        try:
            doc_id = create_doc(docs_service, drive_service, doc_title, DEST_FOLDER_ID)
            populate_doc(docs_service, doc_id, doc_title, headers, row)
            print(f"  ✓  https://docs.google.com/document/d/{doc_id}")
        except HttpError as e:
            print(f"  ✗  HTTP error: {e}")
            errors.append(doc_title)
        except Exception as e:
            print(f"  ✗  Error: {e}")
            errors.append(doc_title)

    print(f"\n{'='*60}")
    print(f"Done!  Created {len(rows) - len(errors)}/{len(rows)} docs.")
    if errors:
        print(f"Failed ({len(errors)}): {', '.join(errors)}")
    print(f"Destination folder: https://drive.google.com/drive/folders/{DEST_FOLDER_ID}")
    print(f"{'='*60}")


if __name__ == '__main__':
    main()
