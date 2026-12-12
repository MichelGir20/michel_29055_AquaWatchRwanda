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

DISTRICTS, SECTORS, WATER_POINT_TYPES, WATER_POINTS, FUNCTIONALITY_STATUSES, STATUS_OBSERVATIONS (historical survey data), FAULT_REPORTS, INSPECTIONS, WORK_ORDERS, MAINTENANCE_RECORDS, TECHNICIANS, APP_USERS, AUDIT_LOG (updated after Phase I). The final design follows data inspection and 3NF normalization in Phase II.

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

**Published diagram link:** [Michel Girinshuti business process diagram link](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=business_process.drawio&dark=auto#R%3Cmxfile%3E%3Cdiagram%20id%3D%22aquawatch-bpmn%22%20name%3D%22AquaWatch%20business%20process%22%3E7V1bc6O4Ev41rpp9SXEHPyZ2kp2queQkMzu1T6cUUGxOMPIIkcv%2B%2BiMJhAHjBGQpJt6kJhMsLkb9fWp1t9TSxJ6tni4xWC%2FoggmE8uInib2fGJZluEE9A8reS5KTNPyipIFjqOybFNwE%2F8Dy0KjLM3jCGaNCwlCCYnXzcIQpSkMSaMMYIwem5fdoaT5rWuwgFsFNyFItkt%2FxRFZiooZxubEnzBeLElVwfLMCoiry4JsCSL0WCuyzyf2DCNEiqPV0wwmTHxCMMV9FzvOVm%2BGYUr63BCaHbeURRl5FjUm8ImeO1uSVUILTHoIkniR0uME3rEzDxCTmErotCxexVHEbj67QykpEWS1Kz6XDzbLzzOUIMy%2FyDZ9bxrMaHnxCg8gyctXOP2dg1%2BAhEtafP0I0gjQg8m5NQmMydSmx%2FQkxPTvFYppRSzjAuQJ%2B3sN14i%2BXLqYWDP68XOarSkpYpQWn69wjHBM4n9AUWbQRxd3gRiXb0ErB59qsilleQnRChL8TC9Z1uC2neK2xw03TFdwo2oFxcfnJrNBycxF9eQNdvSghG8XlNabQWla29C5%2FKcLuq9xuOQ64DLGcZotcxIz7GbW5MxniNBrDGtq0Jvrpd9u%2FqZ%2FApsxdFN8dvX1G9MdMVhgsOJNKoJMCummNDtJIUP%2BU4TB40mM%2FpCC0bK2YbRehtHxVMBo94ERozyNILvHaKJ5FydJDZUL%2FkPLM4LRPaydKX6qM0KTmSedGEqJ0LSNbRlOvRdlOFXSFJzhMnxcxgTerEHIzj7Srqsp1yXVEv9QxoOkvL4l6Nl07s3nLwq6S%2Fe90KAs%2FtMFxgytVnkak%2BdCUWGY0VpS%2FfXAWgKTkmXMaM0JuIdyKqwLOM%2FTD5t7NNT33eHUtxwlQvSOmvvzmH5JHDL9%2Fuv05k%2F65%2FvdXRwWzKeXGzVDQRFutvUGqPnKqJ%2BiFL6IhSLl7nQx3AoasnItHbIK3pzh5975%2FMJ8neEyjP4KqMEKU5ByEs8QwlGcAoIkVXcHLMIi1QrK9N0ReDqcwHagQlZCgxwJgS9imEQb10qWuB1wvExcRWD08oBHRVxvOHFdX4msermY74a4P2C4TOMwBqkyHF5mrCIU1HmIb8RYS4Kxvq1EVm%2FvCepkbD0KdvOcEbhShsfLzFWCRkb6gJEtwZodrp4WLIB8crtepSdlYR0HEaj6Am5hcoWymAfw7PktIgSt6AUJO3EGwvsFx7fF%2BXaci6B1LRgW0hekzrN9toY4phVlx3Nam3idwatN0RnKSRKnFGQRajZa8HYEOSt4y5tpaUZYRBNHjDXPq1vE6riAKcSMZNtEss79ud3dF5dRzxTRylFGy7DD9rbJ0XT%2BTctvsMO0%2Ff3ZQQZ2xObrTRXgUODQ0VAlAwR1dO0X0M3oa8Xp4qykI2fGFl7myUSEqOnBXYkeQfS%2F3Z6ujF%2FboYCtZos3p0ETVEtBk4e03X00%2BjotdtWgeJX2C1b12ugKKtK6mljBLOMDVts0PvPNmdk5mvI5vUN4xfSDge7YfzkJKbi61EXgNXsTNfpioDF6FPrCKvTFguoGPtolNAYuVcjbqAbLd%2FfHb9FL33cqhgUg8BE8W%2F10Q9GyhimGqt29qBvwEq1u86yuG26rb2BdePGeu1TGpk0LO1w0avgUJnkWP8DLxx3m4guDqBtGaTbrxUh%2BjTlO06a3xZCYMCMDc3%2FiQHniHGWPsrNroM9esVDiwM7hGv7OYVZolf%2FR19FmRtotJ2NqqOgWBnrHe3cL5zb19%2BwXm5vKbiHogsxm3cIN4AOAb9MlOFazS%2FBVhDbIQG%2F9vXXpndg5HLtwCaM8KaYybGao6MHONTV05yT7UMsDvHtCvwQP8%2B2%2FMZAThjclS3ivy1hv%2BfZKlHI%2FbhyZUr7hzv3niNY4vmNAIApWlDfbeKbPZrcbOAYqpmiQgTM0jkJBuxzGArGJmCCIYYgwO7iL04g%2BQhuOXktZ21MVvlcv3%2FnD93rPvpfvN30vx1AwPZEMnF10FIrcYwpgBpIwT5gzRWtfTBp%2B1tXmA6Opu5UY14tejtFHm3%2FPbX7qaYi3kIFz046izfvcK4O8r8%2FxAvKcApBAfR71tOVRqzHYBs6VOwrsAobdacSg4yNpKcIrwKTyO4e5vvEzw9WgtcnAeXVHYXFPi1GOhxg%2B0oMkZsHIGRdkxnoHCut%2BM3f6oGm6OoIk5sCpf0fRHk2DG1AYFtbTI8L3zBvGkWR6Qh%2F4LE9HY%2ByXLndkrdEUkxR4RpzxWCbarctEO%2BEPax2AtP1ma%2FRUpMyRfilzxwYnH0P%2Bi9rQPCiFBa48%2B5Ea8fo6SCdotkk1oYxeYwYfbs17dmtMzzEbzFETyxiaankcnTEfK5wlKNvui5mNla%2BjopvOCCC5vvC0pyPGQYZmfh4HpE7RQaM1TN%2FKvvINHd7q0AzQ4%2BiQ3XqLbA%2FfszYZ8%2Bl6VaFGWAMdQ8Oh1QvW3UsT4KISw9YmkFpm4lpKsub2qKpIqhNTXaZWs7mIvmc%2FufaKxo9BrjNNcnWNZsAzsBQEPEOrV8TzqOU6bcrVtlSsbWH1ikaOQa669IDlNw3ZqaOEr72ChGOQ609NcvVafHWUrMVi94rWjUGuuvgaBE2%2BqtGv9p6rTr1%2FvppGq%2BNSowjEUhX%2FYsGathbG9goVjEGwujSBWU0UVGoS2L0c9jEIltZlpo21tqOFte%2FG79Jlx5qO22St5ykR7HtyvPSx1vWarFVkdb0b70ubYD09Zte7cb%2B0CdYPtJhd%2F3r%2Fywx0BAyiQSklKeKZbq%2FEgzcja9%2BrcTNWHgF8%2F52FawmrgXFisDhvVsg8kAocv5rC0jNJpW%2FCyRbYF%2FtngnXki7SWbTFbKZ6WiHTuBXwvP%2BYD%2BB3A1xc59hKmWW4xPVoQXp098hVep4PXmoHqTBWkD0WDpi5%2F0KHtEoopHiFarRPYzQu9SsJ1mwaNZymgRehIxudkZ0L0XSp7C4G%2FoVx76%2Bh4Ray3GljyTtyGaP1AgQIOnV5d7whE%2Bw0pk6zVlGxrylngOirkKhmhOyLKBta0RVnHmKoQrWSM7ngoGxjtXEEVa%2Bg5kiG6I6KsWW3uIZSBo2JehCMZnzsexpqGKKh6LxUTIxzJ%2BNwxUdbzmxPsXFOJySUZnDsiyvpGk7KKei%2FJ4JysYHdKsiXxLcFe0rcy%2FqJXRZvQgn2hStjVqoOVfduywhwlVphkwE6bsCsnb1vc7HNjjfhtz%2B13HmM2H1IOBTFoXEehtdFNtS2CoLyrItDvvrH7tg8KbIupGdsoKmRLsmqj%2B9RuCtpX4nS4b%2BzMyesWWlvjF8L3fL%2BuNtHBXZF5VKas6KM77TtbUSyxgOV%2BMPTy%2FUQYi15FYpBcw5CAdJH0CGmVwwhbi1K%2Fusp33062nM78hV9WRMM6GNJvJes8ivlSt%2FSlFxBnTLY5QSvAvzkpMpPKJVYgfSFW8Pnbzfn1j4lIOft5NT%2F9cT4pM5fIks2evofsQgJuE2ZYGZ%2FyTOQ1sAWXyiN2tkwore0Eh%2FgmBsWjU554yl83%2B2NSbi92%2BnP%2B%2Bcd%2Fv3y%2FPJHiXcf0a8du8s4JWl6GF6igXWkHwmhrX8NtHqIch4KIZIub7BFCAZSs2rnOPEyjU7bbIv14m6Dwvii6iBNxgcy%2BTATgBSxfWSwY3co%2F2kYBw6TYHate0%2F1E6siJlGw391GJdLNc8yGE6koK1Rq3UBfKecpvpS8NnmsX8HzcrPZksRNmFc9sKhfbNFrwFE%2FcgFW9Wk%2F8PDn8FiNvFGJF0UM0Cf84RQoPqLoDSS1jj1ukYu3UA2sZt23CGK5iLTOVxC8beZvIDtcmxHYwgy3EkYt0JG3CcpvDXXa5NsnFjuvbbsDg61X37GKa5%2BA254ycH%2B4o%2BOFpx8%2BSxM8dN35iGdNDqExJp1q88lhFKhb4PHCTCLzWDAFbdZOQ9OBHj585Dp0WtAbMrdLu3tWHmf50zxvUa03ZeIQ3boosDufPerIhgrE7X%2F7hRCobIhi7SIPDiVQ2RBCMXKTTUXQNpmVpjhF4sjEC%2FwNAGQCnlmIAfcmAhBDQaAEUy1YeGkHbaoUkVBtPvmzIQEhovBCOYzjHdBzNWtSXjRoICY0XQuVxAzUQKvdyfckoRSWhsUK4UB7Z7W0d%2BrKRg7EHQ83D%2BYW%2BpKs9fpmOYwTC9H3dmkbSs68kNFoI%2FzU2t2QgodIbo0VwJCFRM9A9Nu7LBi56GWw1zCKQLasFeNmHK0AIxGyyKGWR4TRh5esS11E1OHYAk%2BqKBzaruihrXNMXebsbeeV2Xv8eTTYEYfYac3t%2FWBx0amEgG0%2FoZQb3A4Olzdi9wGgJ2uU%2FvQUdKfdP%2B4tZ1ulXyPk3E%2FPhdItI8NfkmI9MzofzSkQqquyyTmU6RVfWzAuLx%2B9evOkLXPAN6XjxsOQDazv5wG%2FmHrTMS9NQscNOGLzDHd3NLtn%2Fma8ATzMBmeTO284WAtMmAqbRhsBQkf4RvPWeCuf7b4nRCcHNc0bgqsLA%2BHT1hVb%2B5j9f%2FlAFiGm324SrBZE9V498LU1LOimLpUFV27SxfzNrcuYXx9fsl1Y1hg8dZ3%2ByX7FzTOvcnP3CBPJz9CWo9HC4jPljPq0Avqe041uixxErgiBcliDLAWttp1m6XhNY220DKwKe%2BwG758qV2oCdF%2F04kzzrqiksrNhYwSwDCyb0W0geId89hqcdhvEacF92C0tE%2B%2F%2BoegAFHHChZSiMQZFL177lEhcPDmMcJrC6lfsXReZdyN3%2B6kRIXzVP%2BLfULsK1r5XuBa2uJv%2BaFnaVdIR7rr2pjRo%2FsyL7MmVZltyoLPIyRQplFGMYkoRK45SdLVMxS%2BCpxYcF7DhP2fVkSbuSBWvBvL88%2FZ2DX4DwJi30NRMDRiFFGUO5XEo5IEXkfgCQ9CNGiNRDMmz%2FuK8oguyK%2FwM%3D%3C%2Fdiagram%3E%3C%2Fmxfile%3E)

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

## Repository structure

`docs/research/` research log · `docs/business_process/` Phase I diagram and explanation · `docs/design/` Phase II design · `database/setup/` Phase III scripts · `database/ddl/`, `database/dml/`, `database/tests/` Phase IV scripts · `queries/` test queries · `plsql/` Phase V procedures, functions, package and analytical queries · `tests/phase_v/` Phase V test scripts and expected results · `screenshots/` Phase III and Phase IV evidence · `screenshots/phase_v/` Phase V execution evidence · `docs/proposal/` proposal · `docs/presentation/` slides · `data/` dataset · `innovation/` dashboard

## References

Japan International Cooperation Agency. (2025). *JICA project brief note: The project for rural water supply services and infrastructure management development in Rwanda*. https://www.jica.go.jp/oda/project/1904443/__icsFiles/afieldfile/2025/12/02/briefnote_02_en_1.pdf

Murray, A. L., Stone, G., Yang, A. R., Lawrence, N. F., Matthews, H., & Kayser, G. L. (2024). Rural water point functionality estimates and associations: Evidence from nine countries in sub-Saharan Africa and South Asia. *Water Resources Research, 60*(2), Article e2023WR034679. https://doi.org/10.1029/2023WR034679

National Institute of Statistics of Rwanda. (2025). *EICV7 thematic report: Utilities and amenities 2023/24*. https://www.statistics.gov.rw/integrated-household-living-conditions-survey-7-eicv-7/eicv7-thematic-report-utilities-and-amenities-202324

Oracle. (2024). *Oracle Database PL/SQL language reference* (21c). https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/

Rural Water and Sanitation Services Department, Water and Sanitation Corporation. (n.d.). *Data collection by QGIS/QField for O&M work of rural water supply systems in Rwanda*. QField documentation. https://qfield.org/docs/case-studies/rwanda-rural-water.html

Streamlit. (n.d.). *Streamlit documentation*. https://docs.streamlit.io/

Water Point Data Exchange. (2021). *Water For People Rwanda 2021* [Data set]. https://catalog.waterpointdata.org/datasets/wfp-rwanda-621f8339/index.html

Whaley, L., & Cleaver, F. (2017). Can 'functionality' save the community management model of rural water supply? *Water Resources and Rural Development, 9*, 56–66. https://doi.org/10.1016/j.wrr.2017.04.001