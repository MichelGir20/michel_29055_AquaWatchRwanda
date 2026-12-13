# AquaWatch Rwanda — Streamlit Innovation

## Features
This app connects to the actual AquaWatch Oracle PDB using python-oracledb Thin mode. It provides live water-point KPIs and district summaries, a priority queue calculated by `PKG_AQUAWATCH_APP_API.FN_PRIORITY_SCORE`, a map using stored coordinates, an inspection form calling `PKG_AQUAWATCH_APP_API.PR_RECORD_INSPECTION`, and a read-only Phase VI audit monitor.

No sample records or fabricated coordinates are generated. Empty database results are reported as empty.

## Prerequisites
- Oracle AI Database 26ai and the AquaWatch PDB open.
- Phase IV schema, Phase V package and Phase VI audit table installed.
- Python 3.10+.
- Restricted `AQUAWATCH_APP` account created with `sql/01_create_innovation_user.sql`.

## Windows installation
Open Command Prompt in this folder:

```bat
py -m venv .venv
.venv\Scripts\activate
python -m pip install --upgrade pip
pip install -r requirements.txt
copy .env.example .env
notepad .env
```

Set the local database password in `.env`. Never commit that file.

Start the app:

```bat
streamlit run app.py
```

Streamlit normally opens http://localhost:8501. Stop with Ctrl+C.

## Connection settings
- DB_USER: AQUAWATCH_APP
- DB_PASSWORD: local-only password
- DB_DSN: localhost:1521/wed_29055_michel_aquawatch_db
- DB_SCHEMA: MICHEL_ADMIN

Change host, port or service only to match your Oracle listener. The app checks that the connected container name contains AQUAWATCH.

## Security
The app account receives SELECT on only required tables and EXECUTE on PKG_AQUAWATCH_APP_API (a narrow wrapper exposing only the two operations needed by the UI). It receives no direct INSERT, UPDATE or DELETE grants on operational tables. Inspection entry is delegated to the existing PL/SQL package, preserving database validation and Phase VI triggers. No test-date override privilege is granted.

The wrapper delegates to the verified Phase V procedure signature:
`PR_RECORD_INSPECTION(p_water_point_id, p_inspector_id, p_inspection_type, p_planned_date, p_condition_found, p_notes, p_inspection_id OUT, p_new_status IN OUT)`. The app user is not granted EXECUTE on the full Phase V package.

## Troubleshooting
- ORA-12514 / ORA-12541: check listener and PDB service.
- ORA-01017: check local credentials.
- ORA-00942: verify Phase IV/VI objects and grants in the correct PDB.
- ORA-06550 / PLS-00306: confirm package validity and parameter signature.
- Unexpected container message: verify DB_DSN points to the AquaWatch PDB, not CDB$ROOT.

## Evidence to capture
After a successful live run, save genuine screenshots in `innovation/screenshots/`: overview with PDB identity, priority scores, map (or the no-coordinates message), successful inspection with returned ID, and audit monitor. Do not capture credentials.
