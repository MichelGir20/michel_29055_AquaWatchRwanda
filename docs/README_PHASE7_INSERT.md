# Phase VII — README additions

Merge these sections into the existing root README while preserving all Phase 0–VI documentation.

## Phase VII — Documentation, Innovation and Final Presentation

**Restricted PL/SQL interface:** Compile [plsql/packages/03_pkg_aquawatch_app_api.sql](../plsql/packages/03_pkg_aquawatch_app_api.sql) before creating the app account. This wrapper exposes only the two package operations required by the UI.

**Innovation:** Python Streamlit connected to Oracle through python-oracledb. See [innovation/README.md](../innovation/README.md). The application reads live water-point data, calls `PKG_AQUAWATCH_APP_API.FN_PRIORITY_SCORE`, records inspections through `PKG_AQUAWATCH_APP_API.PR_RECORD_INSPECTION`, and displays the Phase VI audit table.

**Security:** The app uses the restricted `AQUAWATCH_APP` account. It receives SELECT on required tables and EXECUTE only on `PKG_AQUAWATCH_APP_API`, but no direct DML privileges on operational tables. Credentials stay in a local ignored `.env` file.

**Execution:** Follow [docs/phase7_runbook.md](phase7_runbook.md) and [innovation/README.md](../innovation/README.md). XAMPP is not required.

**Pipeline:** [docs/pipeline/data_pipeline.svg](pipeline/data_pipeline.svg) shows source workbook through Oracle loading, PL/SQL, security/audit, Streamlit and final outputs.

**Challenges:** Data quality and missing values, normalization, Oracle PDB configuration, transaction ownership, trigger/audit behaviour and secure application integration. Retain only statements you can substantiate in your own defence.

**Future work:** Data refresh, broader coverage, authenticated role-specific workflows, notifications, configurable rules, richer trends and automated end-to-end tests.

**Presentation outline:** See [docs/presentation/PHASE7_PRESENTATION_OUTLINE.md](presentation/PHASE7_PRESENTATION_OUTLINE.md). A PowerPoint export still needs to be prepared and reviewed.
