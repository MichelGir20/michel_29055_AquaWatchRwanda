# AquaWatch Rwanda: Rural Water Point Reliability and Maintenance Prioritization System

**Student:** Michel Girinshuti | **Student ID:** 29055
**Course:** INSY 8311 – Database Development with PL/SQL | **Instructor:** Eric Maniraguha
**Academic year:** 2026–2027, Semester I

## Problem statement
Rural water points in Rwanda can become partly or fully non-functional, leaving communities without reliable water. Nationally, 87% of rural households use an improved drinking-water source, yet non-functioning sources are the most common reason households give for not using their nearest source (NISR, 2025). Weak operation and maintenance is cited as a main cause of low operational rates in rural piped systems (JICA, 2025). Existing national tools collect and map water-system data, but public documentation does not describe a transparent, rule-based way to rank water points for maintenance with an audit trail. AquaWatch fills that gap at prototype level.

## Objectives
**Main objective:** Design and implement an Oracle database with PL/SQL that organizes water-point data and supports maintenance prioritization for the sampled districts in the Water For People Rwanda 2021 dataset.

**Specific objectives**
1. Normalize the WPDx survey data into 3NF tables and load it with documented cleaning rules.
2. Record inspections and maintenance work through PL/SQL procedures with exception handling.
3. Calculate functionality rates and maintenance-priority classes with functions and a package.
4. Enforce business rules and audit changes with triggers.
5. Deliver a Streamlit dashboard connected live to the Oracle database.

## Data source
Water Point Data Exchange (2021). *Water For People Rwanda 2021*: 2,057 valid records, sampled Water For People districts, reports from January 2015 to June 2021.
Link: https://catalog.waterpointdata.org/datasets/wfp-rwanda-621f8339/index.html
Licence: WPDx states that data providers license data under CC BY 4.0 (https://www.waterpointdata.org/?p=1507); attribution is given here. To be re-confirmed when the file is downloaded.
**Limitations:** the data is a snapshot of sampled districts, not all Rwandan water points, and it is not current national data. Records with missing functionality status are stored as "Unknown", not guessed.

## Innovation
**Option:** User interface. **Tool:** Python Streamlit with python-oracledb. The app shows district reliability, maps and priority lists, and records inspections by calling PL/SQL procedures. All rules stay in PL/SQL. Documentation will be in `innovation/`.

## Planned tables (preliminary)
Final design (Phase II): DISTRICTS, SECTORS, CELLS, VILLAGES, TECHNOLOGIES, WATER_POINTS, SURVEY_OBSERVATIONS, WATER_QUALITY_TESTS, WATER_QUALITY_RESULTS, FAULT_REPORTS, INSPECTIONS, WORK_ORDERS, MAINTENANCE_RECORDS, TECHNICIANS, APP_USERS, AUDIT_LOG. See `docs/design/`.

## Planned PL/SQL features
| Feature | Where it is used |
|---|---|
| Procedure `record_inspection` | Saves an inspection and updates the water point's current status |
| Procedure `open_work_order` / `close_work_order` | Creates work orders and closes them after the repair is verified |
| Function `fn_priority_score` | Scores a water point from status, days since inspection, repeat failures and technology |
| Function `fn_functionality_rate` | Percentage of functional water points per district |
| Explicit cursor | Loops through overdue water points to build the maintenance alert list |
| Package `PKG_AQUAWATCH` | Groups the procedures and functions above |
| Trigger (business rule) | Blocks maintenance work on a decommissioned water point |
| Trigger (integrity) | Stops a work order closing before its opening date |
| Audit triggers | Write every insert, update and delete on key tables to AUDIT_LOG |
| Restriction trigger | Blocks changes to master data in restricted periods and logs the denied attempt |
| Custom exceptions | `e_decommissioned_point`, `e_invalid_status`, with clear error messages |

## Phase I – Business Process Modeling
**Selected process:** Water Point Fault Reporting, Inspection, Prioritization and Repair. A community fault report or an overdue inspection leads to inspection, priority scoring, technician assignment, repair, independent on-site verification and closure. The diagram has two BPMN pools (the community, and the District WASH Office with AquaWatch), four decisions (valid report, maintenance required, critical, working after repair) and a nightly scheduled check. Audit triggers, the management dashboard and the monthly archive are described as supporting processes.
**Modeling tool:** diagrams.net (draw.io), BPMN with swimlanes.
**Published diagram link:** [[AQUAWATCH BUSINESS PROCESS DIAGRAM LINK](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=business_process.drawio&dark=auto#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)]
**Supporting documents:**
- Diagram, process definition, actors and data-activity table: [docs/business_process/business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf)
- One-page explanation: [docs/business_process/business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf)
- Editable source: [docs/business_process/business_process.drawio](docs/business_process/business_process.drawio)

**Entities revealed by the model (for Phase II):** FAULT_REPORTS, WORK_ORDERS (one authorized job) kept separate from MAINTENANCE_RECORDS (one row per repair attempt), INSPECTIONS (scheduled, routine and verification), AUDIT_LOG.

## Phase II – Data Sourcing, Normalization and Logical Design
**Raw data:** `data/raw/wfp-rwanda-621f8339.xlsx` (2,062 rows, 39 columns), stored exactly as downloaded. Source, licence, size and the quality counts are in [data/dataset_card.md](data/dataset_card.md). The counts can be re-run with `python data/profile_raw.py`.
**Design:** the raw table becomes 9 related tables in 3NF (DISTRICTS, SECTORS, CELLS, VILLAGES, TECHNOLOGIES, WATER_POINTS, SURVEY_OBSERVATIONS, WATER_QUALITY_TESTS, and the junction table WATER_QUALITY_RESULTS), joined to 7 tables from the Phase I process (FAULT_REPORTS, INSPECTIONS, WORK_ORDERS, MAINTENANCE_RECORDS, TECHNICIANS, APP_USERS, AUDIT_LOG).
- Normalization from UNF to 3NF with real rows and the field mapping: [docs/design/normalization.md](docs/design/normalization.md)
- Logical ERD (crow's foot): [docs/design/erd.png](docs/design/erd.png)
- Data dictionary: [docs/design/data_dictionary.md](docs/design/data_dictionary.md)

## Phase III – Database (PDB) Creation
**Oracle version:** Oracle AI Database 26ai (multitenant: container database `FREE`).
**Pluggable database:** `wed_29055_michel_aquawatch_db` (pattern GroupName_StudentID_FirstName_ProjectName_DB, lowercase, 30 characters or fewer). It is opened and its state is saved, so it opens automatically after a restart.
**Admin user:** `michel_admin` with the DBA role inside the PDB; default tablespace `aquawatch_data`, temporary tablespace `aquawatch_temp`, unlimited quota on the data and index tablespaces.

| Tablespace | Type | Initial size | Autoextend | Maximum |
|---|---|---|---|---|
| aquawatch_data | Permanent (tables) | 100M | NEXT 10M | 1G |
| aquawatch_idx | Permanent (indexes) | 50M | NEXT 10M | 500M |
| aquawatch_temp | Temporary | 50M | NEXT 10M | 500M |

**Scripts** (run in this order, from the repository root; details in each file header):
1. [database/setup/01_create_pdb.sql](database/setup/01_create_pdb.sql): create, open and save the state of the PDB
2. [database/setup/02_create_user.sql](database/setup/02_create_user.sql): create `michel_admin`, grant DBA, test the login
3. [database/setup/03_tablespaces.sql](database/setup/03_tablespaces.sql): create the three tablespaces, set the user's defaults and quotas
4. [database/setup/04_archive_log.sql](database/setup/04_archive_log.sql): show the archive log mode, explain why it is a CDB setting, enable ARCHIVELOG on the local installation only
5. [database/setup/05_verify.sql](database/setup/05_verify.sql): verification queries

**Enterprise Manager Express:** EM Express is desupported in Oracle AI Database 26ai, so the Task 5 evidence uses the SQL Developer DBA panel, as the brief allows. The HTTPS port 5555 (55 plus the last two digits of the student ID) is still set in `05_verify.sql`.
**Evidence:** the `screenshots/` folder holds the query output and SQL Developer screenshots; each shows the PDB name, the user and the date and time.
**Next phase:** the tables from `docs/design/` are created in this PDB, tables in `aquawatch_data` and indexes in `aquawatch_idx`.

## Phase IV – Tables, Data Loading and Validation
**Design (Part A):** the Phase II logical design became 16 Oracle tables with 18 foreign keys, 47 check constraints and 17 explicit indexes. The final ERD is [docs/design/erd.png](docs/design/erd.png) (source: [erd.drawio](docs/design/erd.drawio)). The data dictionary, with the justification of every table, the data type and reason for every column, the delete-rule table and the foreign-key decision table, is [docs/design/data_dictionary.md](docs/design/data_dictionary.md).

**Build (Part B)**, run as `michel_admin` in the PDB, in this order:
1. [database/ddl/01_create_tables.sql](database/ddl/01_create_tables.sql): 16 tables in `aquawatch_data`, parents first, with named NOT NULL and DEFAULT
2. [database/ddl/02_constraints.sql](database/ddl/02_constraints.sql): primary, unique, check and foreign keys, all named, ENABLED and VALIDATED
3. [database/ddl/03_indexes.sql](database/ddl/03_indexes.sql): foreign-key, composite and function-based indexes in `aquawatch_idx`
4. [database/ddl/04_views.sql](database/ddl/04_views.sql): 6 views (reporting, summary, WITH READ ONLY, WITH CHECK OPTION)

**Load (Part C):**
5. [database/dml/05_staging_load.sql](database/dml/05_staging_load.sql) and [05_staging_load.ctl](database/dml/05_staging_load.ctl): the raw file as text into `stg_wfp_raw` with SQL*Loader (input: `data/processed/wfp_rwanda_staging.csv`, made by `data/make_staging_csv.py`)
6. [database/dml/06_clean.sql](database/dml/06_clean.sql): 17 cleaning steps on a copy; rows changed by each step are logged in `stg_cleaning_log`
7. [database/dml/07_load_tables.sql](database/dml/07_load_tables.sql): parent tables first, then child tables

**Tests:** [08_constraint_tests.sql](database/tests/08_constraint_tests.sql) (one rejected statement per constraint type), [09_cascade_tests.sql](database/tests/09_cascade_tests.sql) (CASCADE, SET NULL and NO ACTION demonstrated), [10_validation.sql](database/tests/10_validation.sql) (row counts, orphans, constraint status, calculated values). Test queries are in [queries/](queries/), including the execution plan before and after an index.

**Result after loading:** 3 districts, 48 sectors, 220 cells, 870 villages, 8 technologies, 2,061 water points, 2,061 survey observations and 6,720 water-quality results. The calculated service score matches the source score for all 2,061 water points.

**Working tables:** `stg_wfp_raw`, `stg_wfp_clean` and `stg_cleaning_log` exist only for the load and are not part of the ERD.
**Evidence:** `screenshots/` holds the results of every script, each showing the PDB name.


## Phase V – PL/SQL Development

Phase V implements the database's operational business logic using Oracle PL/SQL. It builds on the Phase IV schema by introducing reusable procedures, functions, a package, explicit cursor processing, bulk operations, analytical queries, exception handling and transaction management.

**Implementation approach:** The package `PKG_AQUAWATCH` centralizes the core business logic. Individual standalone procedure and function scripts are also provided as database entry points that delegate to the corresponding package subprograms. This satisfies the individual-object script requirement while avoiding duplication of the underlying business rules.

### Procedures

Five procedures are provided:

1. `PR_RECORD_INSPECTION`: records an inspection and updates the water point's operational status and inspection information.
2. `PR_OPEN_WORK_ORDER`: opens a work order for a reported fault and handles the assignment and report workflow.
3. `PR_RECORD_MAINTENANCE`: records a maintenance or repair attempt.
4. `PR_REFRESH_FAULT_PRIORITIES`: processes fault reports for priority refresh using cursor-based bulk processing.
5. `PR_VERIFY_AND_CLOSE`: records an independent verification outcome and closes or reopens the relevant work order according to the result.

### Functions

Four functions are provided:

1. `FN_SERVICE_SCORE`: calculates a service score for a water point using the project's defined scoring rules.
2. `FN_FUNCTIONALITY_RATE`: calculates the functionality rate for a district.
3. `FN_PRIORITY_SCORE`: calculates a maintenance-priority score using the project's operational indicators.
4. `FN_OPEN_WORK_ORDER_COUNT`: returns the number of open work orders associated with a technician.

### Package

`PKG_AQUAWATCH` groups the related procedures and functions into one reusable PL/SQL interface.

- **Package specification:** declares the public procedures and functions.
- **Package body:** implements the business logic.
- **Private subprogram:** provides internal validation functionality used by the package without exposing that helper as part of its public interface.

The package keeps business rules inside Oracle so that different applications, including the planned Streamlit interface, can call the same database logic.

### Explicit cursor and bulk processing

The priority-refresh operation uses an explicit cursor to identify fault reports requiring processing. It uses `BULK COLLECT` with a fetch limit to retrieve rows in batches and `FORALL` to perform bulk updates.

This reduces repeated SQL-to-PL/SQL context switching when processing multiple records and demonstrates bulk processing in a practical AquaWatch maintenance workflow.

### Exception handling and transactions

The Phase V subprograms include exception handling for invalid inputs, missing records, business-rule violations and relevant Oracle errors. Custom errors and understandable messages are used to communicate failures.

The package uses transaction-safe processing with savepoints and rollback-to-savepoint where appropriate. The procedures do not independently commit the caller's entire transaction; transaction ownership remains with the calling application or script. This allows a caller to decide whether to commit or roll back a complete business operation.

### Analytical queries and window functions

Four analytical SQL scripts demonstrate window functions:

| Script | Window function / technique | Business purpose |
|---|---|---|
| `01_latest_observation_per_point.sql` | `ROW_NUMBER()` | Identifies the latest survey observation for each water point. |
| `02_district_coverage_lag.sql` | `LAG()` | Compares district-level results with the preceding row in the ordered result set. |
| `03_service_score_ranking.sql` | `RANK()` | Ranks water points by their calculated service score. |
| `04_running_people_served.sql` | `SUM() OVER()` | Calculates a running total of people served. |

These queries support analysis of water-point reliability, comparison between districts, maintenance prioritization and the estimated population served.

### Testing and verification

The Phase V test scripts are located in `tests/phase_v/`:

1. `00_compile_check.sql`: checks the compilation status of the Phase V package, procedures and functions.
2. `01_function_tests.sql`: tests function calculations and input-handling scenarios.
3. `02_cursor_bulk_test.sql`: tests the explicit cursor and bulk-processing operation.
4. `03_procedure_workflow_test.sql`: tests the operational procedure workflow, including inspection, work-order and maintenance operations.
5. `04_transaction_rollback_test.sql`: demonstrates transaction rollback and checks that changes from the rolled-back transaction do not remain.

`EXPECTED_RESULTS.md` documents the expected test outcomes and provides a place to record actual execution results. The test scripts are intended to cover normal, edge and invalid-input scenarios, as well as transaction behavior.

**Execution:** Phase V scripts are run as `MICHEL_ADMIN` in the project PDB, after Phase IV tables, constraints, indexes, views and data have been created and loaded. The package specification and body are compiled first, followed by the individual procedures and functions, compilation checks, functional tests, cursor/bulk tests, procedure workflow tests, transaction tests and analytical queries.

**Evidence:** `screenshots/phase_v/` is reserved for genuine SQL Developer execution evidence, including the PDB name, compilation results, test outputs and analytical query results.

**Documentation:** [plsql/README.md](plsql/README.md) contains the detailed Phase V technical documentation, including the design explanations, naming conventions, exception-handling decisions, transaction strategy and testing information.

## Phase VI – Advanced Programming and Auditing

Phase VI extends AquaWatch Rwanda with advanced PL/SQL programming, date-based DML restrictions, public-holiday management, audit logging, simple and compound triggers, database security controls, SQL injection protection and SQL performance tracing.

The purpose of this phase is to ensure that important database operations follow defined business rules and that both permitted and rejected attempts can be reviewed through an audit trail.

### Date-based DML restriction policy

The implementation introduces a restriction on INSERT, UPDATE and DELETE operations across five operational tables:

- `WATER_POINTS`
- `FAULT_REPORTS`
- `INSPECTIONS`
- `WORK_ORDERS`
- `MAINTENANCE_RECORDS`

The policy denies these operations from Monday to Friday. Operations are also denied on dates recorded in the `HOLIDAYS` table.

Saturdays and Sundays are permitted unless the date is registered as a public holiday. This provides a clear distinction between ordinary weekdays, permitted weekends and restricted public holidays.

The `HOLIDAYS` table stores public-holiday dates and their descriptions. The upcoming-month period is calculated dynamically using Oracle date functions:

- The first day of the upcoming month is calculated using `ADD_MONTHS(TRUNC(SYSDATE,'MM'),1)`.
- The first day of the month after that is calculated using `ADD_MONTHS(TRUNC(SYSDATE,'MM'),2)`.
- The first date is included, while the second date is an exclusive upper boundary.

This approach automatically handles changes in month and year, including the December-to-January transition.

### Audit architecture

Phase VI preserves the existing Phase IV `AUDIT_LOG` table, which records changes to business records. A separate table named `DML_ATTEMPT_AUDIT` is introduced to record the result of each date-policy check.

The attempt-audit table records information such as:

- Database session username.
- Date and time of the attempt.
- Target table.
- DML operation.
- Policy decision (`ALLOWED` or `DENIED`).
- Supporting information about the attempt.

The package `PKG_AQUAWATCH_PHASE6` centralizes the policy-checking and audit functionality.

An autonomous transaction is used when writing the attempt-audit record. This allows a denied attempt to remain in the audit table even after the original DML statement is cancelled by the trigger.

The trigger raises application error `-20061` when an operation violates the date policy. The audit record is written independently so that the denial remains available for review.

An `ALLOWED` audit entry means that the date-policy check passed. It does not guarantee that subsequent constraints will pass or that the outer transaction will eventually be committed.

### Simple and compound triggers

Simple triggers are implemented for:

- `FAULT_REPORTS`
- `INSPECTIONS`
- `WORK_ORDERS`
- `MAINTENANCE_RECORDS`

These triggers check the current date against the policy, record the decision in `DML_ATTEMPT_AUDIT` and prevent restricted operations.

A compound trigger is implemented for `WATER_POINTS`. It uses multiple timing sections within one trigger:

- **BEFORE STATEMENT:** checks the date policy and records the policy decision.
- **AFTER EACH ROW:** tracks the rows affected by the statement.
- **AFTER STATEMENT:** reports the accumulated row count.

The compound trigger demonstrates how shared state can be maintained across different trigger timing sections. It also allows statement-level information to be processed after individual row operations.

Simple triggers are appropriate for the other operational tables because they only need to enforce the date policy and record the result. The compound trigger demonstrates additional functionality where shared state and multiple timing sections are useful.

### Database security and access control

Phase VI introduces role-based access control to separate responsibilities and apply the principle of least privilege.

The implementation defines the following roles:

| Role | Responsibility |
|---|---|
| `AQUAWATCH_EMPLOYEE_ROLE` | Performs the required operational SELECT and DML operations, subject to the date-policy triggers. |
| `AQUAWATCH_AUDITOR_ROLE` | Reviews audit records and holiday information through read-only access. |
| `AQUAWATCH_HOLIDAY_ADMIN_ROLE` | Maintains the public-holiday calendar. |
| `AQUAWATCH_READONLY_ROLE` | Reads operational data without permission to modify it. |

The administrator-controlled test-date functionality is kept separate from ordinary employee privileges. Employees should not be able to change the simulated date used to test the policy.

A read-only user is prevented from performing DML through Oracle's privilege system. Such an attempt is rejected because the user lacks the required database privileges.

### SQL injection protection

SQL injection protection is demonstrated using bind variables rather than constructing SQL statements by concatenating untrusted input.

A harmless test payload such as:

```sql
' OR '1'='1
```

is supplied as a bind value. Oracle treats the supplied value as data rather than interpreting it as part of the SQL command.

The implementation therefore demonstrates the importance of parameterized SQL and avoiding unsafe dynamic SQL construction with untrusted input.

### SQL Trace and TKPROF performance analysis

Two different database workloads are used for performance tracing:

1. A read/reporting workload.
2. An operational DML workload.

SQL Trace is enabled while each workload is executed. The resulting trace files are then formatted using TKPROF for easier analysis.

The two TKPROF reports can be compared using:

- Parse count and parse time.
- Execute count and execute time.
- Fetch count and fetch time.
- CPU time and elapsed time.
- Disk reads.
- Buffer gets.

These measurements help identify whether a workload spends more time parsing, executing or fetching data, and whether database I/O contributes significantly to its execution time.

The actual performance measurements are taken from the generated TKPROF output files rather than estimated or hard-coded in this README.

### Phase VI implementation files

The Phase VI implementation is organised into the following files:

| File | Purpose |
|---|---|
| `plsql/triggers/01_create_holidays_and_attempt_audit.sql` | Creates the `HOLIDAYS` and `DML_ATTEMPT_AUDIT` tables. |
| `plsql/triggers/02_pkg_aquawatch_phase6.sql` | Creates the Phase VI policy-checking and audit package. |
| `plsql/triggers/03_test_date_control.sql` | Provides administrator-controlled date simulation for policy testing. |
| `plsql/triggers/04_simple_triggers.sql` | Creates the simple policy triggers for four operational tables. |
| `plsql/triggers/05_compound_water_points_trigger.sql` | Creates the compound trigger for `WATER_POINTS`. |
| `plsql/triggers/06_security_roles.sql` | Defines the Phase VI security roles and associated privileges. |
| `plsql/triggers/07_policy_trigger_tests.sql` | Tests weekday, weekend and public-holiday policy scenarios. |
| `plsql/triggers/08_security_and_injection_tests.sql` | Demonstrates access-control and bind-variable SQL injection protection tests. |
| `plsql/run_phase6.sql` | Provides the Phase VI script execution sequence. |
| `queries/phase6_audit_queries.sql` | Contains queries for reviewing audit records and policy decisions. |
| `trace/README.md` | Explains the SQL Trace and TKPROF workflow. |
| `docs/phase6_report.md` | Documents the Phase VI implementation, design decisions, testing, security and performance analysis. |

### Phase VI testing and results

The Phase VI test scenarios were completed successfully. The tests covered the date restrictions, audit logging, trigger behaviour, access control and SQL injection protection.

| Test scenario | Result |
|---|---|
| INSERT attempt on a weekday | PASS – denied by the date policy. |
| UPDATE attempt on a weekday | PASS – denied by the date policy. |
| DELETE attempt on a weekday | PASS – denied by the date policy. |
| INSERT attempt on a permitted weekend | PASS – allowed by the date policy. |
| DML attempt on a registered public holiday | PASS – denied by the date policy. |
| Audit logging for allowed attempts | PASS – policy decision recorded. |
| Audit logging for denied attempts | PASS – denial recorded independently of the cancelled DML operation. |
| Database username and operation details in the audit trail | PASS – attempt information recorded. |
| Clear error message for a denied operation | PASS – application error returned. |
| Enforcement across the five operational tables | PASS – simple and compound triggers implemented. |
| SQL injection bind-variable demonstration | PASS – supplied payload treated as data. |
| Read-only user attempting DML | PASS – operation rejected due to insufficient privileges. |
| SQL Trace and TKPROF for two workloads | PASS – both workloads traced and formatted. |

The test-date control also allows weekend and holiday policy scenarios to be demonstrated without depending on the actual day of execution. The simulated date is restored after testing.

**Phase VI result:** The database now includes date-based DML enforcement, public-holiday management, a separate audit trail for allowed and denied policy attempts, simple and compound triggers, role-based access control, SQL injection protection practices and a SQL Trace/TKPROF performance-analysis workflow.

The detailed Phase VI report is available in [docs/phase6_report.md](docs/phase6_report.md). The actual trace measurements and supporting execution evidence should be consulted in their respective project files.

## Repository structure

`docs/research/` research log · `docs/business_process/` Phase I diagram and explanation · `docs/design/` Phase II design · `database/setup/` Phase III scripts · `database/ddl/`, `database/dml/`, `database/tests/` Phase IV scripts · `queries/` Phase V and Phase VI audit and test queries · `plsql/` Phase V procedures, functions, package and analytical queries · `plsql/triggers/` Phase VI holiday tables, audit package, triggers, security roles and tests · `tests/phase_v/` Phase V test scripts and expected results · `trace/` Phase VI SQL Trace and TKPROF documentation and outputs · `screenshots/` Phase III and Phase IV evidence · `screenshots/phase_v/` Phase V execution evidence · `docs/phase6_report.md` Phase VI report · `docs/proposal/` proposal · `docs/presentation/` slides · `data/` dataset · `innovation/` dashboard

## References

Japan International Cooperation Agency. (2025). *JICA project brief note: The project for rural water supply services and infrastructure management development in Rwanda*. https://www.jica.go.jp/oda/project/1904443/__icsFiles/afieldfile/2025/12/02/briefnote_02_en_1.pdf

Murray, A. L., Stone, G., Yang, A. R., Lawrence, N. F., Matthews, H., & Kayser, G. L. (2024). Rural water point functionality estimates and associations: Evidence from nine countries in sub-Saharan Africa and South Asia. *Water Resources Research, 60*(2), Article e2023WR034679. https://doi.org/10.1029/2023WR034679

National Institute of Statistics of Rwanda. (2025). *EICV7 thematic report: Utilities and amenities 2023/24*. https://www.statistics.gov.rw/integrated-household-living-conditions-survey-7-eicv-7/eicv7-thematic-report-utilities-and-amenities-202324

Oracle. (2024). *Oracle Database PL/SQL language reference* (21c). https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/

Rural Water and Sanitation Services Department, Water and Sanitation Corporation. (n.d.). *Data collection by QGIS/QField for O&M work of rural water supply systems in Rwanda*. QField documentation. https://qfield.org/docs/case-studies/rwanda-rural-water.html

Streamlit. (n.d.). *Streamlit documentation*. https://docs.streamlit.io/

Water Point Data Exchange. (2021). *Water For People Rwanda 2021* [Data set]. https://catalog.waterpointdata.org/datasets/wfp-rwanda-621f8339/index.html

Whaley, L., & Cleaver, F. (2017). Can 'functionality' save the community management model of rural water supply? *Water Resources and Rural Development, 9*, 56–66. https://doi.org/10.1016/j.wrr.2017.04.001


## Phase VII — Documentation, Innovation and Final Presentation

Phase VII completes AquaWatch Rwanda with a Python Streamlit application connected to the local Oracle PDB, a restricted application account, evidence of the live integration, end-to-end documentation and the final presentation.

### 1. Innovation: Streamlit connected to Oracle

The application is implemented in [`innovation/app.py`](innovation/app.py) using Streamlit, Pandas, python-oracledb Thin mode and python-dotenv. It connects to the AquaWatch PDB as `AQUAWATCH_APP`, not as the schema owner.

**Application identity**

| Setting | Value |
|---|---|
| Database | Oracle AI Database 26ai |
| PDB | `WED_29055_MICHEL_AQUAWATCH_DB` |
| PDB service | `wed_29055_michel_aquawatch_db` |
| Application database user | `AQUAWATCH_APP` |
| Schema owner | `MICHEL_ADMIN` |
| Local application URL | `http://localhost:8501` |

**Dashboard features**

1. **Overview:** reads active water-point totals, status categories and district summaries from Oracle.
2. **Maintenance priorities:** calculates scores through `MICHEL_ADMIN.PKG_AQUAWATCH_APP_API.FN_PRIORITY_SCORE`. The demonstration evaluates at most 300 active water points per refresh.
3. **Map:** plots stored latitude and longitude values; the application does not fabricate coordinates.
4. **Record inspection:** submits inspection data through `PKG_AQUAWATCH_APP_API.PR_RECORD_INSPECTION`, which delegates to the existing Phase V business package.
5. **Audit monitor:** provides read-only access to the Phase VI `DML_ATTEMPT_AUDIT` records.

### 2. Observed dashboard results

The committed overview screenshot records these values returned by the connected Oracle PDB at the time of capture:

| Measure | Observed value |
|---|---:|
| Active water points | 2,061 |
| Functional | 1,833 |
| Needs maintenance | 145 |
| Unknown status | 83 |

The district summary in the same evidence shows:

| District | Water points | Functional | Functionality (%) |
|---|---:|---:|---:|
| Gicumbi | 860 | 742 | 86.28 |
| Kicukiro | 577 | 541 | 93.76 |
| Rulindo | 624 | 550 | 88.14 |
| **Total** | **2,061** | **1,833** | — |

These are application/database snapshot values, not current nationwide estimates. The underlying dataset covers sampled Water For People districts of Gicumbi, Kicukiro and Rulindo; it is not a complete inventory of every water point in Rwanda.

The maintenance queue screenshot shows real water-point identifiers and scores returned by the Oracle package function. The map screenshot shows plotted records from stored coordinates. The audit screenshot shows records read from the Phase VI attempt-audit table.

### 3. Restricted application API and security

The Phase VII application uses the narrow definer-rights wrapper [`plsql/packages/03_pkg_aquawatch_app_api.sql`](plsql/packages/03_pkg_aquawatch_app_api.sql). It exposes only `FN_PRIORITY_SCORE` and `PR_RECORD_INSPECTION`, delegating to the established Phase V package.

The application account receives SELECT privileges on the tables needed by the dashboard and EXECUTE on `PKG_AQUAWATCH_APP_API`. It is not granted EXECUTE on the full operational package, direct INSERT/UPDATE/DELETE privileges on operational tables, or the Phase VI test-date override privilege. Inspection writes therefore go through database-side validation and existing Phase VI triggers.

| File | Responsibility |
|---|---|
| [`sql/01_create_innovation_user.sql`](sql/01_create_innovation_user.sql) | Creates the restricted `AQUAWATCH_APP` account and required grants. |
| [`plsql/packages/03_pkg_aquawatch_app_api.sql`](plsql/packages/03_pkg_aquawatch_app_api.sql) | Exposes only the two application operations. |
| [`tests/01_phase7_privilege_smoke_test.sql`](tests/01_phase7_privilege_smoke_test.sql) | Checks PDB context and application privileges. |
| [`innovation/.env.example`](innovation/.env.example) | Documents local connection variables without credentials. |
| [`innovation/.gitignore`](innovation/.gitignore) | Excludes local secrets and Python environment/cache files. |

The actual password belongs only in the local, untracked `innovation/.env` file. Never commit database credentials. XAMPP is not required: Streamlit runs its own local development server and this innovation does not use Apache, PHP or MySQL.

### 4. Dataset, database design and pipeline

The source is the Water For People Rwanda 2021 dataset published through the Water Point Data Exchange (WPDx). The raw workbook is [`data/raw/wfp-rwanda-621f8339.xlsx`](data/raw/wfp-rwanda-621f8339.xlsx); the dataset card is [`data/dataset_card.md`](data/dataset_card.md). The workbook contains 2,062 data rows and 39 columns, including one placeholder row without a water-point identifier; 2,061 rows have identifiers. The dataset card documents the CC BY 4.0 attribution basis, missing-value patterns, mixed types, date range and geographic limitations. Cite WPDx and retain attribution when reusing the data.

The relational design is documented in [`docs/design/normalization.md`](docs/design/normalization.md), [`docs/design/erd.png`](docs/design/erd.png) and [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md). The implemented schema includes 16 tables, 18 foreign keys, 47 check constraints, 17 indexes and 6 views. The Phase IV load includes 2,061 water points and 2,061 survey observations, with 3 districts, 48 sectors, 220 cells, 870 villages and 8 technologies.

The end-to-end pipeline is shown in [`docs/pipeline/data_pipeline.svg`](docs/pipeline/data_pipeline.svg):
1. WPDx source workbook and raw-data profiling.
2. Data-quality assessment, normalization and relational design.
3. Oracle PDB, schema and tablespace setup.
4. Staging, cleaning and loading.
5. PL/SQL business logic and analytical queries.
6. Trigger-enforced policy, role-based access and autonomous audit logging.
7. Streamlit connection through the restricted application API.
8. Reliability summaries, maintenance-priority queue, map and audit review.

The Phase I process model is available in [`docs/business_process/business_process.drawio`](docs/business_process/business_process.drawio) and [`docs/business_process/business_process_diagram.pdf`](docs/business_process/business_process_diagram.pdf).

### 5. Phase VII execution and verification

The local setup sequence is documented in [`docs/phase7_runbook.md`](docs/phase7_runbook.md) and [`innovation/README.md`](innovation/README.md):
1. Confirm the AquaWatch PDB and Phase IV–VI objects.
2. Compile `PKG_AQUAWATCH_APP_API` as `MICHEL_ADMIN`.
3. Create or verify `AQUAWATCH_APP` and its grants.
4. Run the Phase VII privilege smoke checks.
5. Create a Python virtual environment and install `innovation/requirements.txt`.
6. Copy `.env.example` to a local `.env`, enter the local password, and run `streamlit run app.py`.
7. Exercise the five dashboard sections and compare application results with SQL queries in SQL Developer.

The student reports that the local application walkthrough and database integration completed successfully. The committed screenshots provide supporting visual evidence. The inspection screenshot illustrates the inspection form; show the returned inspection ID and resulting database row during the live defence.

### 6. Phase VII evidence

Genuine screenshots are committed under [`innovation/screenshots/`](innovation/screenshots/):

| Evidence | Screenshot |
|---|---|
| Oracle PDB and object verification | [`phase7_01_oracle_environment.PNG`](innovation/screenshots/phase7_01_oracle_environment.PNG) |
| Restricted API compilation | [`phase7_02_app_api_compilation.PNG`](innovation/screenshots/phase7_02_app_api_compilation.PNG) |
| Application-user privileges | [`phase7_03_app_user_privileges.PNG`](innovation/screenshots/phase7_03_app_user_privileges.PNG) |
| Live dashboard overview and KPIs | [`phase7_04_dashboard_overview.PNG`](innovation/screenshots/phase7_04_dashboard_overview.PNG) |
| Oracle-calculated maintenance priority queue | [`phase7_05_maintenance_priorities.PNG`](innovation/screenshots/phase7_05_maintenance_priorities.PNG) |
| Water-point map | [`phase7_06_water_point_map.PNG`](innovation/screenshots/phase7_06_water_point_map.PNG) |
| Inspection form | [`phase7_07_successful_inspection.PNG`](innovation/screenshots/phase7_07_successful_inspection.PNG) |
| Phase VI audit monitor | [`phase7_08_audit_monitor.PNG`](innovation/screenshots/phase7_08_audit_monitor.PNG) |

The screenshots show the captured environment and application screens; live values may change as the database is updated. They do not replace a live demonstration.

### 7. Challenges, limitations and future work

Engineering considerations include inconsistent source representations of missing values (empty, `N/A`, and `No Data`), mixed data types, normalization of repeated geographic names, Oracle PDB/service configuration, transaction ownership between PL/SQL and the caller, trigger/audit behaviour, and integration through a least-privilege database account.

The dataset is a historical snapshot of sampled districts, not a live nationwide inventory. Its source data does not provide the complete inspection and maintenance history; those operational records are created through AquaWatch workflows. The dashboard's priority view is capped at 300 active water points per refresh.

Future enhancements include scheduled data refresh, wider geographic coverage, authenticated role-specific workflows, notifications, configurable inspection and priority rules, trend analysis and automated integration tests.

### 8. Final presentation and defence

The final presentation contains no more than ten slides and is stored at [`docs/presentation/GrpWED_29055_Michel_AquaWatchRwanda_presentation.pptx`](docs/presentation/GrpWED_29055_Michel_AquaWatchRwanda_presentation.pptx). The supporting speaking guide is [`docs/presentation/SPEAKER_NOTES.md`](docs/presentation/SPEAKER_NOTES.md).

Recommended live demonstration order: repository and README → PDB identity → PL/SQL package/function → policy trigger and audit decision → Streamlit overview → priority queue and map → inspection workflow → audit monitor → data pipeline and future work.

### References

- Water Point Data Exchange. (2021). *Water For People Rwanda 2021* [Data set]. https://catalog.waterpointdata.org/datasets/wfp-rwanda-621f8339/index.html
- Oracle. (2024). *Oracle Database PL/SQL language reference* (21c). https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/
- Streamlit. (n.d.). *Streamlit documentation*. https://docs.streamlit.io/
- python-oracledb. (n.d.). *python-oracledb documentation*. https://python-oracledb.readthedocs.io/
