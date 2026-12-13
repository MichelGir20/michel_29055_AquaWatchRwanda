# Phase VII Runbook — AquaWatch Rwanda

**Student:** Michel Girinshuti | **Student ID:** 29055 | **Group:** Wednesday (WED)  
**Course:** INSY 8311 — Database Development with PL/SQL  
**PDB:** `WED_29055_MICHEL_AQUAWATCH_DB`

## 1. Merge and inspect
These files are being added on a separate branch so the completed Phase 0–VI work remains unchanged. Review the branch before merging it into the default branch.

## 2. Confirm the Oracle environment
Connect as MICHEL_ADMIN to service `wed_29055_michel_aquawatch_db` and run:

```sql
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN ('PKG_AQUAWATCH','DML_ATTEMPT_AUDIT','WATER_POINTS')
ORDER BY object_type, object_name;
```

Confirm the expected PDB and that the Phase IV–VI objects exist and are valid.

## 3. Create the restricted app account
Review `sql/01_create_innovation_user.sql`, replace the placeholder password locally, and execute it as MICHEL_ADMIN in the AquaWatch PDB. Never commit the edited file with the actual password. If the user already exists, do not rerun CREATE USER; inspect grants and apply only missing ones.

## 4. Verify privileges
Run `tests/01_phase7_privilege_smoke_test.sql` as MICHEL_ADMIN. Then connect as AQUAWATCH_APP and run the commented SELECT and function checks. Confirm no direct operational-table DML grants exist.

## 5. Run Streamlit on Windows
From the repository's innovation folder:

```bat
py -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
notepad .env
streamlit run app.py
```

Set the local password in `.env`. The browser normally opens at http://localhost:8501. XAMPP is not required: Streamlit provides its own local web server; Apache, PHP and MySQL are not used.

## 6. Demonstration sequence
1. Overview: show active water-point KPIs and district summary.
2. Priority queue: show Oracle package function scores.
3. Map: explain that only stored coordinates are plotted.
4. Inspection: submit only if a suitable active inspector and water point exist; show the returned inspection ID.
5. Audit monitor: show actual Phase VI DML-attempt audit records.

Do not claim the live demonstration is complete until these actions have been executed against your own PDB.

## 7. Pipeline, challenges and future work
The pipeline is source workbook → profiling/normalization → Oracle PDB → cleaning/loading → PL/SQL business logic → trigger/security/audit → Streamlit → management outputs.

Discuss only challenges you can substantiate and explain: heterogeneous source values and missing fields, normalization and referential integrity, PDB/service configuration, transaction ownership, trigger/audit behaviour, and least-privilege integration.

Future work: scheduled dataset refresh, broader district coverage, authenticated role-specific workflows, notifications, configurable inspection/priority rules, richer time-series analysis and automated integration tests.

## 8. Submission and defence
Capture genuine screenshots in `screenshots/` and `innovation/screenshots/`, without secrets. Rehearse repository/README → PDB → PL/SQL function/procedure → denied trigger attempt and audit row → Streamlit → pipeline. Submit the presentation and repository link as instructed by the course. This project automation does not send or submit coursework for you.
