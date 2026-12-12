# AquaWatch Rwanda — Phase V: PL/SQL Development

**Student:** Michel Girinshuti · **Student ID:** 29055 · **Group:** Wednesday (as recorded in the Phase IV scripts)  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Database:** Oracle Database 26ai · **PDB:** `WED_29055_MICHEL_AQUAWATCH_DB` · **Schema:** `MICHEL_ADMIN`

> This folder documents Phase V only. The root `README.md` is the overall project README.

## 1. Architecture and avoidance of duplicated business logic

`PKG_AQUAWATCH` is the single implementation layer for the business rules. Its public procedures and functions are the canonical implementations; the individual scripts under `procedures/` and `functions/` create thin standalone database entry points that delegate to the package. They contain no second copy of the business rules. This satisfies the deliverable requirement for one script per standalone procedure/function while keeping validation, DML, transaction handling and calculations centralized.

The package contains five procedures:

| Procedure | Purpose | Parameters / modes |
|---|---|---|
| `PR_RECORD_INSPECTION` | Records a completed inspection, updates water-point status and next inspection date. | IDs/details `IN`; generated inspection ID `OUT`; new status `IN OUT`. |
| `PR_OPEN_WORK_ORDER` | Assigns an active technician to a non-closed report; moves report to `In progress`. | Report/technician IDs `IN`; work-order ID `OUT`; report status `IN OUT`. |
| `PR_RECORD_MAINTENANCE` | Records a repair attempt and technician-reported outcome. | Work details `IN`; maintenance ID `OUT`. |
| `PR_REFRESH_FAULT_PRIORITIES` | Recalculates priority classes for active fault reports in batches. | Updated-row count `OUT`. |
| `PR_VERIFY_AND_CLOSE` | Independent inspector verifies the latest unverified attempt; closes or reopens the case. | Work order/inspector/result `IN`; final status `IN OUT`. |

The package contains four functions: `FN_SERVICE_SCORE`, `FN_FUNCTIONALITY_RATE`, `FN_PRIORITY_SCORE`, and `FN_OPEN_WORK_ORDER_COUNT`. They calculate the latest survey's service score, district known-response functionality percentage, maintenance risk score, and technician active workload respectively.

The package body has a private helper, `ASSERT_ACTIVE_INSPECTOR`, which validates that a user exists, is active, and has the `Inspector` role. It is private because callers should use business operations, not invoke internal validation directly.

## 2. Explicit cursor and bulk processing

`PR_REFRESH_FAULT_PRIORITIES` declares the explicit cursor `C_OPEN_FAULTS`. It fetches `FAULT_REPORT_ID` and the derived priority in batches using `FETCH ... BULK COLLECT ... LIMIT 100`, then applies the updates using `FORALL`. This reduces PL/SQL-to-SQL context switches compared with updating one row per loop iteration. The cursor is closed normally and in the exception handler. The procedure reports the number of rows updated through its `OUT` parameter.

The `tests/phase_v/02_cursor_bulk_test.sql` test invokes this procedure, reports the affected count, and rolls the changes back so the test does not permanently alter the queue.

## 3. Window-function analytics

| Script | Window function | Business question / decision supported |
|---|---|---|
| `01_latest_observation_per_point.sql` | `ROW_NUMBER` | What is the latest known condition for each point? |
| `02_district_coverage_lag.sql` | `LAG` | How does district survey coverage compare with the preceding district alphabetically? |
| `03_service_score_ranking.sql` | `RANK` | Which points rank highest/lowest within each district? |
| `04_running_people_served.sql` | `SUM ... OVER` | How does the cumulative population served build within each district? |

The `LAG` query compares alphabetically ordered districts; it is not presented as a time-series comparison.

## 4. Exceptions and messages

Each package subprogram has an exception section. Expected conditions are translated to understandable `RAISE_APPLICATION_ERROR` messages where appropriate; unexpected Oracle errors are re-raised after the procedure rolls back to its local savepoint. The implementation handles predefined exceptions including `NO_DATA_FOUND`, `DUP_VAL_ON_INDEX`, `TOO_MANY_ROWS`, and `ZERO_DIVIDE` where relevant. The individual standalone wrappers also have exception sections and re-raise package errors without hiding their original Oracle/application error codes.

## 5. Transaction design

The package does not issue `COMMIT`. Each data-changing package procedure establishes a savepoint and rolls back to that savepoint if its own operation fails. The calling application or test script owns the final transaction boundary: it commits only after the complete business workflow succeeds, or rolls back if a later step fails. This permits the inspection/report/work-order/maintenance/verification workflow to remain atomic.

## 6. Datatype resilience and changeable values

Parameters and local variables are anchored to table columns using `%TYPE`, so they inherit the column datatype and size after recompilation. Status/type literals currently follow Phase IV check constraints. The six-month inspection interval and priority weights are policy decisions documented in the package body; if these policies become administrator-configurable, they should move to a configuration table rather than be scattered through code.

## 7. Phase IV schema and test-data verification

The code was reconciled against `database/ddl/01_create_tables.sql` and `database/ddl/02_constraints.sql`. In particular:

- `APP_USERS.ROLE` allows `Coordinator`, `Inspector`, `Technician`, `Manager`; `IS_ACTIVE` is `Y`/`N`.
- `TECHNICIANS.EMPLOYER_TYPE` is `District` or `Contracted`; `IS_ACTIVE` is `Y`/`N`.
- `FAULT_REPORTS.REPORTER_ROLE` is `Community representative` or `Caretaker`; status is `Open`, `Awaiting assignment`, `In progress`, or `Closed`.
- `WORK_ORDERS.STATUS` is `Open`, `Closed`, or `Reopened`; a reopened order requires `REOPEN_REASON`.
- `INSPECTIONS.INSPECTION_TYPE` is `Routine`, `Fault`, or `Verification`; status is `Scheduled`, `Completed`, or `Cancelled`.
- Maintenance outcomes are `Repaired` / `Not repaired`; verification results are `Working` / `Not working`.

Test scripts select active demo users, technicians and water points from the database at runtime rather than assuming that identity values start at 1. The Phase IV load script inserts demo users and technicians, but their generated IDs are not hard-coded.

## 8. Run order

Run in SQL Developer using **Run Script (F5)**, connected as `MICHEL_ADMIN` to the project PDB. First verify the connection:

```sql
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') AS schema_name
FROM dual;
```

Then run, in order:

1. `packages/01_pkg_aquawatch_spec.sql`
2. `packages/02_pkg_aquawatch_body.sql`
3. `procedures/01_...sql` through `procedures/05_...sql` in numeric order
4. `functions/01_...sql` through `functions/04_...sql` in numeric order
5. `../tests/phase_v/00_compile_check.sql`
6. `../tests/phase_v/01_function_tests.sql`
7. `../tests/phase_v/02_cursor_bulk_test.sql`
8. `../tests/phase_v/03_procedure_workflow_test.sql`
9. `../tests/phase_v/04_transaction_rollback_test.sql`
10. Run each query in `analytics/`.

`run_phase_v.sql` is a SQL*Plus/SQL Developer script runner. If SQL Developer does not resolve relative `@@` paths from the runner's folder, run the numbered scripts individually using the paths above.

## 9. Tests and evidence

Tests cover normal calls, invalid IDs/values, a full operational workflow, cursor/bulk execution and transaction rollback. Workflow and cursor tests roll back their test changes. The rollback test verifies that a work order created within a transaction is absent after rollback. The compile test checks object validity and `USER_ERRORS`.

**Important:** SQL source and test logic have been statically reviewed against the supplied Phase IV DDL. This archive does not contain a live connection to your local Oracle instance, so compilation/runtime results must be captured by running the scripts in SQL Developer. Do not label expected results as actual execution evidence. Save screenshots showing the PDB, schema, script and output in `screenshots/phase_v/`.

## 10. Rubric mapping

- 5 procedures (including `IN`, `OUT`, `IN OUT`) — `procedures/` and package.
- 4 functions — `functions/` and package.
- Package specification/body and private helper — `packages/`.
- Explicit cursor + `BULK COLLECT` + `FORALL` — `PR_REFRESH_FAULT_PRIORITIES`.
- 4 analytic/window queries — `analytics/`.
- Exception handling — package subprograms and standalone wrappers.
- Savepoint/rollback and caller-controlled commit — package and transaction tests.
- Normal/edge/invalid test coverage — `tests/phase_v/`.
