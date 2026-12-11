# Data dictionary (Phase IV: final design)

This extends the Phase II dictionary with the Oracle data types, sizes, constraint names, table justifications, the foreign-key decision table and the index and view lists. Every table, column, constraint and index below is generated from the same definition as the scripts in `database/ddl/`, so the dictionary, the ERD (`erd.png`) and the tables created in Oracle match exactly.

Naming: primary key `pk_<table>`, foreign key `fk_<child>_<parent>`, unique `uq_<table>_<columns>`, check `ck_<table>_<column>`, NOT NULL `nn_<table>_<column>` (named so that no system-generated `SYS_C...` name is used), index `idx_<table>_<column>`, view `vw_<purpose>`.

Working tables (not part of the model): `stg_wfp_raw` (the raw file as text), `stg_wfp_clean` (the cleaned copy) and `stg_cleaning_log` (rows changed by each cleaning step). They exist only for the load in Part C and are not drawn in the ERD.

## 1. Referential actions

### 1.1 The four rules (completed)

| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | Oracle deletes, in the same transaction, every child row that points to the deleted parent row, and then their own children in turn. | When a child row has no meaning without its parent and holds no history to protect: the test results of one survey visit, the repair attempts of one work order. Avoided for audit or repair history. |
| ON DELETE SET NULL | Supported (the foreign key column must allow NULL) | The parent row is deleted and the foreign key column of its children becomes NULL; the children stay. | When the child is a record in its own right and the link to the parent is optional: an inspection can outlive its fault report, and audit entries must outlive the user. |
| NO ACTION / RESTRICT | NO ACTION is Oracle's default (no clause written). The RESTRICT keyword does not exist in Oracle. | Oracle refuses the delete with ORA-02292 while any child still points to the parent; nothing is changed. | The safe default for reference data and history: districts, villages, technologies, water points with reports, technicians with work orders. It forces a deliberate clean-up, or the use of an is_active flag instead of deleting. |
| ON UPDATE CASCADE | Not supported in Oracle | Not available: a changed parent key is not copied to the children, and updating a key that children reference fails with ORA-02292. | Not applicable; see 1.3 for how keys are handled instead. |

### 1.2 Foreign-key decision table

| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| fk_sectors_districts | SECTORS | DISTRICTS | NO ACTION | A district with sectors must not disappear; the location hierarchy is reference data. |
| fk_cells_sectors | CELLS | SECTORS | NO ACTION | Cells would be orphaned; deleting a sector must be a deliberate clean-up. |
| fk_villages_cells | VILLAGES | CELLS | NO ACTION | Villages would be orphaned. |
| fk_water_points_villages | WATER_POINTS | VILLAGES | NO ACTION | Water points must never be lost because a village row is removed. |
| fk_water_points_technologies | WATER_POINTS | TECHNOLOGIES | NO ACTION | A technology in use cannot be deleted. |
| fk_survey_observations_water_points | SURVEY_OBSERVATIONS | WATER_POINTS | ON DELETE CASCADE | A survey visit has no meaning without its water point. |
| fk_water_quality_results_survey_observations | WATER_QUALITY_RESULTS | SURVEY_OBSERVATIONS | ON DELETE CASCADE | Test results belong to one visit and are meaningless alone. |
| fk_water_quality_results_water_quality_tests | WATER_QUALITY_RESULTS | WATER_QUALITY_TESTS | NO ACTION | A test type that has results must not be deleted. |
| fk_fault_reports_water_points | FAULT_REPORTS | WATER_POINTS | NO ACTION | Fault history must survive; decommission a water point with is_active instead of deleting it. |
| fk_fault_reports_app_users | FAULT_REPORTS | APP_USERS | NO ACTION | The registering user is part of the record; deactivate users instead of deleting them. |
| fk_inspections_water_points | INSPECTIONS | WATER_POINTS | NO ACTION | Inspection history must survive. |
| fk_inspections_fault_reports | INSPECTIONS | FAULT_REPORTS | ON DELETE SET NULL | An inspection stays on record if the fault report is removed; routine inspections already have no report. |
| fk_inspections_app_users | INSPECTIONS | APP_USERS | NO ACTION | The inspector is part of the record. |
| fk_work_orders_fault_reports | WORK_ORDERS | FAULT_REPORTS | NO ACTION | Repair history must not vanish with a fault report. |
| fk_work_orders_technicians | WORK_ORDERS | TECHNICIANS | NO ACTION | A technician with work orders cannot be deleted; set is_active to N instead. |
| fk_maintenance_records_work_orders | MAINTENANCE_RECORDS | WORK_ORDERS | ON DELETE CASCADE | Repair attempts exist only as part of their work order. |
| fk_maintenance_records_inspections | MAINTENANCE_RECORDS | INSPECTIONS | ON DELETE SET NULL | The repair attempt stays if its verification inspection is removed; it simply becomes unverified. |
| fk_audit_log_app_users | AUDIT_LOG | APP_USERS | ON DELETE SET NULL | Audit entries must be kept even when a user is removed. |

Summary: 3 foreign keys use ON DELETE CASCADE, 3 use ON DELETE SET NULL and 12 use NO ACTION. The three rules are demonstrated in `database/tests/09_cascade_tests.sql`.

### 1.3 How key updates are handled without ON UPDATE CASCADE

Oracle has no ON UPDATE CASCADE, so the design avoids changing keys at all. Every table except WATER_POINTS uses a surrogate key (an identity number) that never changes. If the natural key water_point_id ever had to change, an UPDATE would fail with ORA-02292 while child rows exist. The safe way is one transaction in a PL/SQL procedure: insert a new parent row with the new key, UPDATE the child rows to point to it, then delete the old parent row. The alternative is to declare the foreign keys DEFERRABLE and update parent and children before the COMMIT; this project does not need that, because it never changes keys.

## 2. Tables

### DISTRICTS

**Purpose:** Stores each district covered by the survey (Gicumbi, Kicukiro, Rulindo). It is the top level of the location hierarchy.

**Normalization (3NF):** Own table because the district name is a transitive dependency: water point -> village -> cell -> sector -> district. Storing it once removes repeated text and update anomalies.

**Keys:** Surrogate key district_id (a district name could be corrected or translated). district_name is UNIQUE because no two districts share a name.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| district_id | NUMBER(10) | No | PK pk_districts<br>NOT NULL nn_districts_district_id<br>IDENTITY (generated always) | Surrogate identifier. Never changes, so child tables keep a stable link. |
| district_name | VARCHAR2(30) | No | UQ uq_districts_district_name<br>CK ck_districts_district_name<br>NOT NULL nn_districts_district_name | Name of the district. Required and unique; the longest name in the data has 8 characters. Rules: Stops leading or trailing spaces, the data problem found in the raw file ("Unprotected Spring "). No two districts share a name. |

### SECTORS

**Purpose:** Stores each sector. A sector belongs to exactly one district.

**Normalization (3NF):** Own table: sector depends on the cell chain, and the district depends on the sector (transitive dependency removed from the raw row).

**Keys:** Surrogate key sector_id. A sector name is only unique inside its district, so UNIQUE (district_id, sector_name).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| sector_id | NUMBER(10) | No | PK pk_sectors<br>NOT NULL nn_sectors_sector_id<br>IDENTITY (generated always) | Surrogate identifier of the sector. |
| district_id | NUMBER(10) | No | FK fk_sectors_districts → DISTRICTS<br>UQ uq_sectors_district_id_sector_name<br>NOT NULL nn_sectors_district_id | District that contains the sector. Mandatory: a sector cannot float without a district. Rules: A sector name is unique only inside its district. |
| sector_name | VARCHAR2(40) | No | UQ uq_sectors_district_id_sector_name<br>CK ck_sectors_sector_name<br>NOT NULL nn_sectors_sector_name | Name of the sector. Unique within its district; the data has 48 sectors. Rules: Stops leading or trailing spaces, the data problem found in the raw file ("Unprotected Spring "). A sector name is unique only inside its district. |

### CELLS

**Purpose:** Stores each cell. A cell belongs to exactly one sector.

**Normalization (3NF):** Own table: the cell determines its sector, so the sector is stored once per cell, not once per water point.

**Keys:** Surrogate key cell_id because 19 cell names occur under more than one sector, so the name cannot be the key. UNIQUE (sector_id, cell_name).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| cell_id | NUMBER(10) | No | PK pk_cells<br>NOT NULL nn_cells_cell_id<br>IDENTITY (generated always) | Surrogate identifier of the cell. |
| sector_id | NUMBER(10) | No | FK fk_cells_sectors → SECTORS<br>UQ uq_cells_sector_id_cell_name<br>NOT NULL nn_cells_sector_id | Sector that contains the cell. Mandatory. Rules: A cell name is unique only inside its sector (19 names are reused). |
| cell_name | VARCHAR2(40) | No | UQ uq_cells_sector_id_cell_name<br>CK ck_cells_cell_name<br>NOT NULL nn_cells_cell_name | Name of the cell. Unique within its sector; the data has 220 cells. Rules: Stops leading or trailing spaces, the data problem found in the raw file ("Unprotected Spring "). A cell name is unique only inside its sector (19 names are reused). |

### VILLAGES

**Purpose:** Stores each village (the smallest location in the data). A village belongs to exactly one cell.

**Normalization (3NF):** Own table: the village determines its cell, sector and district, so those facts are not repeated on every water point.

**Keys:** Surrogate key village_id because 103 village names occur under more than one cell. UNIQUE (cell_id, village_name), plus a case-insensitive unique index so "Gatete" and "gatete" cannot coexist in one cell.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| village_id | NUMBER(10) | No | PK pk_villages<br>NOT NULL nn_villages_village_id<br>IDENTITY (generated always) | Surrogate identifier of the village. |
| cell_id | NUMBER(10) | No | FK fk_villages_cells → CELLS<br>UQ uq_villages_cell_id_village_name<br>NOT NULL nn_villages_cell_id | Cell that contains the village. Mandatory. Rules: A village name is unique only inside its cell (103 names are reused). |
| village_name | VARCHAR2(60) | No | UQ uq_villages_cell_id_village_name<br>CK ck_villages_village_name<br>NOT NULL nn_villages_village_name | Name of the village. Unique within its cell; the data has 870 villages. Rules: Stops leading or trailing spaces, the data problem found in the raw file ("Unprotected Spring "). A village name is unique only inside its cell (103 names are reused). |

### TECHNOLOGIES

**Purpose:** Stores the types of water point technology and whether each counts as improved.

**Normalization (3NF):** Own table: the technology determines whether it is improved (transitive dependency), and the raw file split one attribute over two columns (improved and unimproved).

**Keys:** Surrogate key technology_id. UNIQUE (technology_name, is_improved) because "Other (please specify)" can be improved or unimproved.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| technology_id | NUMBER(10) | No | PK pk_technologies<br>NOT NULL nn_technologies_technology_id<br>IDENTITY (generated always) | Surrogate identifier of the technology. |
| technology_name | VARCHAR2(80) | No | UQ uq_technologies_technology_name_is_improved<br>CK ck_technologies_technology_name<br>NOT NULL nn_technologies_technology_name | Name such as Public Tap or Protected Spring. The longest has 37 characters. Rules: Stops leading or trailing spaces, the data problem found in the raw file ("Unprotected Spring "). The same name may exist once as improved and once as unimproved. |
| is_improved | CHAR(1) | No | UQ uq_technologies_technology_name_is_improved<br>CK ck_technologies_is_improved<br>NOT NULL nn_technologies_is_improved | Y if the technology is an improved source, N if not. It feeds the service score. Rules: Only Y or N. The same name may exist once as improved and once as unimproved. |

### WATER_POINTS

**Purpose:** Stores each physical water point. It holds facts that do not change from survey to survey, plus the status AquaWatch keeps up to date.

**Normalization (3NF):** In 3NF: every column depends on water_point_id only. Location text moved to VILLAGES and technology facts to TECHNOLOGIES (transitive dependencies). Survey answers moved to SURVEY_OBSERVATIONS because they belong to a visit, not to the water point.

**Keys:** Natural primary key water_point_id (the source Unique ID): it is stable, already unique in the data (2,061 of 2,061) and is the key operators know. No two water points may share it.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| water_point_id | VARCHAR2(40) | No | PK pk_water_points<br>NOT NULL nn_water_points_water_point_id | Source Unique ID. Natural key; the longest ID has 25 characters. Carries a neutral prefix after cleaning. |
| village_id | NUMBER(10) | No | FK fk_water_points_villages → VILLAGES<br>NOT NULL nn_water_points_village_id | Village where the water point is. Mandatory because every record has a location. |
| technology_id | NUMBER(10) | No | FK fk_water_points_technologies → TECHNOLOGIES<br>NOT NULL nn_water_points_technology_id | Technology of the water point. Mandatory: every loaded record has one. |
| supply_type | VARCHAR2(20) | Yes | CK ck_water_points_supply_type | Piped System or Handpump; decides which water quantity measure applies. Optional: 4 unprotected springs have none. Rules: The two values the source uses. |
| latitude | NUMBER(10,7) | No | CK ck_water_points_latitude<br>NOT NULL nn_water_points_latitude | Latitude in decimal degrees, kept to 7 decimals (about 1 cm). Used by the dashboard map. Rules: Rwanda lies between about 1 and 3 degrees south; rejects swapped or mistyped coordinates. |
| longitude | NUMBER(10,7) | No | CK ck_water_points_longitude<br>NOT NULL nn_water_points_longitude | Longitude in decimal degrees, kept to 7 decimals. Rules: Rwanda lies between about 28.8 and 31 degrees east. |
| elevation_m | NUMBER(8,2) | Yes | CK ck_water_points_elevation_m | Height above sea level in metres. Optional: 14 records have none. Rules: No water point is below sea level in Rwanda. |
| current_status | VARCHAR2(20) | No | CK ck_water_points_current_status<br>NOT NULL nn_water_points_current_status<br>DEFAULT 'Unknown' | Status kept by AquaWatch (Functional, Needs maintenance, Unknown). Starts from the latest good overall condition and changes with inspections and closed work orders. Rules: Fixed list of statuses used by the process. |
| is_active | CHAR(1) | No | CK ck_water_points_is_active<br>NOT NULL nn_water_points_is_active<br>DEFAULT 'Y' | Y while in service, N once decommissioned. Lets the system reject fault reports for decommissioned points without deleting history. Rules: Only Y or N. |
| next_inspection_date | DATE | Yes | — | Due date of the next inspection, set when an inspection is saved. Empty until the first inspection. |

### SURVEY_OBSERVATIONS

**Purpose:** Stores one survey visit to one water point: the date and the service indicators recorded that day.

**Normalization (3NF):** In 3NF: every column depends on observation_id. Separate from WATER_POINTS because WPDx data is collected annually, so one water point will have many visits. The four test columns (a repeating group) moved to WATER_QUALITY_RESULTS. The service score and level, which can be calculated, are not stored.

**Keys:** Surrogate key observation_id. UNIQUE (water_point_id, observation_date): a water point cannot be recorded twice at the same moment.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| observation_id | NUMBER(10) | No | PK pk_survey_observations<br>NOT NULL nn_survey_observations_observation_id<br>IDENTITY (generated always) | Surrogate identifier of the visit. |
| water_point_id | VARCHAR2(40) | No | FK fk_survey_observations_water_points → WATER_POINTS<br>UQ uq_survey_observations_water_point_id_observation_date<br>NOT NULL nn_survey_observations_water_point_id | Water point that was visited. Mandatory. Rules: A water point cannot be recorded twice at the same moment. |
| observation_date | DATE | No | UQ uq_survey_observations_water_point_id_observation_date<br>CK ck_survey_observations_observation_date<br>NOT NULL nn_survey_observations_observation_date | Date and time of the visit (converted from the Excel serial number). Required to order visits. Rules: Rejects impossible dates such as 1900-01-00 from a bad conversion. A water point cannot be recorded twice at the same moment. |
| users_served | NUMBER(7) | No | CK ck_survey_observations_users_served<br>NOT NULL nn_survey_observations_users_served | Number of people using the water point. Required in every record; the largest is 1,060. Rules: A count of people cannot be negative. |
| functional_over_3_months | CHAR(1) | Yes | CK ck_survey_observations_functional_over_3_months | Y if the water point has not been out of service for more than 3 months. Optional: 104 records are marked N/A or No Data. Rules: Yes/no flag stored as Y or N. |
| source_protected | CHAR(1) | Yes | CK ck_survey_observations_source_protected | Y if the source is protected. Optional because it was not asked for every record. Rules: Yes/no flag stored as Y or N. |
| meets_users_standard | CHAR(1) | Yes | CK ck_survey_observations_meets_users_standard | Y if the number of users meets the standard (300 or fewer). Kept as recorded; marked N/A in 81 records. Rules: Yes/no flag stored as Y or N. |
| out_of_service_or_broken | CHAR(1) | Yes | CK ck_survey_observations_out_of_service_or_broken | Out-of-service or breakdown answer (meaning of Y and N to be confirmed with the source). Optional. Rules: Yes/no flag stored as Y or N. |
| broken_once_per_month_or_less | CHAR(1) | Yes | CK ck_survey_observations_broken_once_per_month_or_less | Y if breakdowns happen at most once a month. Asked only when the point was out of service, so mostly empty by design. Rules: Yes/no flag stored as Y or N. |
| broken_one_day_or_less | CHAR(1) | Yes | CK ck_survey_observations_broken_one_day_or_less | Y if breakdowns last a day or less. Asked only when the point was out of service. Rules: Yes/no flag stored as Y or N. |
| out_of_service_one_day_or_less_per_month | CHAR(1) | Yes | CK ck_survey_observations_out_of_service_one_day_or_less_per_month | Y if out of service for a day or less per month over the last year. Rules: Yes/no flag stored as Y or N. |
| water_available_on_visit | CHAR(1) | Yes | CK ck_survey_observations_water_available_on_visit | Y if water was available on the day of the visit. Rules: Yes/no flag stored as Y or N. |
| seconds_to_fill_20l | NUMBER(8,3) | Yes | CK ck_survey_observations_seconds_to_fill_20l | Seconds to fill a 20-litre container (flow measure). Optional; must be positive. Rules: Filling a container takes time. |
| liters_per_person_per_day | NUMBER(10,2) | Yes | CK ck_survey_observations_liters_per_person_per_day | Litres per person per day; piped systems only. Cannot be negative. Rules: A volume cannot be negative. |
| meets_quantity_standard | CHAR(1) | Yes | CK ck_survey_observations_meets_quantity_standard | Y if the water quantity meets the standard. Rules: Yes/no flag stored as Y or N. |
| meets_quality_standard | CHAR(1) | Yes | CK ck_survey_observations_meets_quality_standard | Y if the water quality meets the standard, as recorded by the source (N/A for 81 records, 77 of which have test results). Rules: Yes/no flag stored as Y or N. |
| good_overall_condition | CHAR(1) | Yes | CK ck_survey_observations_good_overall_condition | Y if the water point is in good overall condition and functioning. Main input for current_status and the service score. Rules: Yes/no flag stored as Y or N. |

### WATER_QUALITY_TESTS

**Purpose:** Stores the list of water-quality tests (E. coli, residual chlorine, bacteria, other contaminant).

**Normalization (3NF):** Own table: the four test columns in the raw file were a repeating group, so the test names became rows.

**Keys:** Surrogate key test_id. test_name is UNIQUE so a test cannot be listed twice.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| test_id | NUMBER(10) | No | PK pk_water_quality_tests<br>NOT NULL nn_water_quality_tests_test_id<br>IDENTITY (generated always) | Surrogate identifier of the test. |
| test_name | VARCHAR2(40) | No | UQ uq_water_quality_tests_test_name<br>NOT NULL nn_water_quality_tests_test_name | Name of the test. Required and unique. Rules: A test is listed once. |

### WATER_QUALITY_RESULTS

**Purpose:** Junction table: one result for each survey visit and test.

**Normalization (3NF):** Resolves the many-to-many link between SURVEY_OBSERVATIONS and WATER_QUALITY_TESTS. In 2NF/3NF: meets_standard depends on the whole key (observation and test).

**Keys:** Composite primary key (observation_id, test_id): a visit can have each test only once.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| observation_id | NUMBER(10) | No | PK pk_water_quality_results<br>FK fk_water_quality_results_survey_observations → SURVEY_OBSERVATIONS<br>NOT NULL nn_water_quality_results_observation_id | Visit on which the test was recorded. Part of the key. |
| test_id | NUMBER(10) | No | PK pk_water_quality_results<br>FK fk_water_quality_results_water_quality_tests → WATER_QUALITY_TESTS<br>NOT NULL nn_water_quality_results_test_id | Test that was recorded. Part of the key. |
| meets_standard | CHAR(1) | No | CK ck_water_quality_results_meets_standard<br>NOT NULL nn_water_quality_results_meets_standard | Y if the water meets the standard for this test. Required: a result without a verdict is meaningless. Rules: Only Y or N. |

### APP_USERS

**Purpose:** Stores the people who use the AquaWatch app (coordinator, inspector, technician, manager).

**Normalization (3NF):** In 3NF: every column depends on user_id; the role is a plain attribute with a CHECK list.

**Keys:** Surrogate key user_id. username is UNIQUE because it is the login name.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| user_id | NUMBER(10) | No | PK pk_app_users<br>NOT NULL nn_app_users_user_id<br>IDENTITY (generated always) | Surrogate identifier of the user. |
| username | VARCHAR2(30) | No | UQ uq_app_users_username<br>NOT NULL nn_app_users_username | Login name. Required and unique. Rules: The login name identifies one user. |
| full_name | VARCHAR2(80) | No | NOT NULL nn_app_users_full_name | Full name shown in reports and on the audit trail. |
| role | VARCHAR2(20) | No | CK ck_app_users_role<br>NOT NULL nn_app_users_role | Coordinator, Inspector, Technician or Manager; decides what the user may do (Phase V and VI rules). Rules: The four roles of the process. |
| is_active | CHAR(1) | No | CK ck_app_users_is_active<br>NOT NULL nn_app_users_is_active<br>DEFAULT 'Y' | Y while the account is in use. Users are deactivated, not deleted, to keep history intact. Rules: Only Y or N. |

### TECHNICIANS

**Purpose:** Stores the technicians who carry out repairs.

**Normalization (3NF):** In 3NF: every column depends on technician_id.

**Keys:** Surrogate key technician_id (names are not unique and phone numbers change).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| technician_id | NUMBER(10) | No | PK pk_technicians<br>NOT NULL nn_technicians_technician_id<br>IDENTITY (generated always) | Surrogate identifier of the technician. |
| technician_name | VARCHAR2(80) | No | NOT NULL nn_technicians_technician_name | Full name of the technician. |
| employer_type | VARCHAR2(20) | No | CK ck_technicians_employer_type<br>NOT NULL nn_technicians_employer_type | District (district employee) or Contracted (maintenance operator). Rules: The two employer types in Phase I. |
| phone | VARCHAR2(20) | Yes | — | Contact number. Optional; kept out of the public dashboard. |
| is_active | CHAR(1) | No | CK ck_technicians_is_active<br>NOT NULL nn_technicians_is_active<br>DEFAULT 'Y' | Y while the technician can be assigned. Rules: Only Y or N. |

### FAULT_REPORTS

**Purpose:** Stores each fault reported to the District WASH Office (Phase I steps 2 to 4 and 15).

**Normalization (3NF):** In 3NF: every column depends on fault_report_id; the water point and the registering user are held by foreign key, not copied.

**Keys:** Surrogate key fault_report_id: reports have no natural identifier.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| fault_report_id | NUMBER(10) | No | PK pk_fault_reports<br>NOT NULL nn_fault_reports_fault_report_id<br>IDENTITY (generated always) | Surrogate identifier of the report. |
| water_point_id | VARCHAR2(40) | No | FK fk_fault_reports_water_points → WATER_POINTS<br>NOT NULL nn_fault_reports_water_point_id | Water point the fault concerns. Mandatory. |
| registered_by | NUMBER(10) | No | FK fk_fault_reports_app_users → APP_USERS<br>NOT NULL nn_fault_reports_registered_by | User who registered the report; needed for accountability. |
| reported_date | DATE | No | CK ck_fault_reports_closed_date<br>NOT NULL nn_fault_reports_reported_date<br>DEFAULT SYSDATE | Date the fault was reported. Defaults to today. Rules: A report cannot be closed before it was reported. |
| description | VARCHAR2(500) | No | NOT NULL nn_fault_reports_description | What the reporter says is wrong. Required so the inspector knows what to look for. |
| reporter_role | VARCHAR2(30) | No | CK ck_fault_reports_reporter_role<br>NOT NULL nn_fault_reports_reporter_role | Community representative or Caretaker, as modeled in Phase I. Rules: The reporting role modeled in Phase I. |
| priority_class | VARCHAR2(10) | Yes | CK ck_fault_reports_priority_class | Critical, High, Medium or Low. Empty until the priority calculation runs (Phase I steps 6 to 8). Rules: The four priority classes. |
| status | VARCHAR2(25) | No | CK ck_fault_reports_status<br>CK ck_fault_reports_status_closed_date<br>NOT NULL nn_fault_reports_status<br>DEFAULT 'Open' | Open, Awaiting assignment, In progress or Closed. Starts as Open. Rules: The report life cycle. The closing date exists exactly when the report is Closed. |
| closed_date | DATE | Yes | CK ck_fault_reports_closed_date<br>CK ck_fault_reports_status_closed_date | Date the report was closed. Must be filled exactly when the status is Closed and never be before reported_date. Rules: A report cannot be closed before it was reported. The closing date exists exactly when the report is Closed. |
| outcome | VARCHAR2(500) | Yes | — | Result recorded when the report is closed. |

### INSPECTIONS

**Purpose:** Stores each scheduled, routine or verification inspection (Phase I steps 4, 5 and 12).

**Normalization (3NF):** In 3NF: every column depends on inspection_id; links to the water point, fault report and inspector are foreign keys.

**Keys:** Surrogate key inspection_id: one water point has many inspections over time.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| inspection_id | NUMBER(10) | No | PK pk_inspections<br>NOT NULL nn_inspections_inspection_id<br>IDENTITY (generated always) | Surrogate identifier of the inspection. |
| water_point_id | VARCHAR2(40) | No | FK fk_inspections_water_points → WATER_POINTS<br>NOT NULL nn_inspections_water_point_id | Water point inspected. Mandatory. |
| fault_report_id | NUMBER(10) | Yes | FK fk_inspections_fault_reports → FAULT_REPORTS | Fault report that triggered the inspection. Optional: routine inspections from the nightly overdue check have none. |
| inspector_id | NUMBER(10) | No | FK fk_inspections_app_users → APP_USERS<br>NOT NULL nn_inspections_inspector_id | User assigned as inspector. Mandatory. |
| inspection_type | VARCHAR2(15) | No | CK ck_inspections_inspection_type<br>NOT NULL nn_inspections_inspection_type | Routine, Fault or Verification (Verification checks a repair). Rules: The three inspection types of the process. |
| planned_date | DATE | No | NOT NULL nn_inspections_planned_date | Date the inspection is planned; created when the coordinator schedules it. |
| actual_date | DATE | Yes | CK ck_inspections_actual_date | Date the inspection took place. Empty while Scheduled; required once Completed. Rules: A completed inspection must say when it happened. |
| status | VARCHAR2(15) | No | CK ck_inspections_status<br>CK ck_inspections_actual_date<br>NOT NULL nn_inspections_status<br>DEFAULT 'Scheduled' | Scheduled, Completed or Cancelled. Starts as Scheduled. Rules: The inspection life cycle. A completed inspection must say when it happened. |
| condition_found | VARCHAR2(200) | Yes | — | Condition recorded on site. |
| notes | VARCHAR2(1000) | Yes | — | Free-text observations from the inspector. |

### WORK_ORDERS

**Purpose:** Stores each authorised repair job (Phase I steps 10, 13 and 14).

**Normalization (3NF):** Separate from MAINTENANCE_RECORDS: one work order can have several repair attempts, so attempts cannot sit in the work order row (repeating group).

**Keys:** Surrogate key work_order_id. A work order is reopened, not recreated, after a failed repair.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| work_order_id | NUMBER(10) | No | PK pk_work_orders<br>NOT NULL nn_work_orders_work_order_id<br>IDENTITY (generated always) | Surrogate identifier of the work order. |
| fault_report_id | NUMBER(10) | No | FK fk_work_orders_fault_reports → FAULT_REPORTS<br>NOT NULL nn_work_orders_fault_report_id | Fault report the job answers. Mandatory. |
| technician_id | NUMBER(10) | No | FK fk_work_orders_technicians → TECHNICIANS<br>NOT NULL nn_work_orders_technician_id | Technician assigned. Mandatory. |
| opened_date | DATE | No | CK ck_work_orders_closed_date<br>NOT NULL nn_work_orders_opened_date<br>DEFAULT SYSDATE | Date the work order was opened. Defaults to today. Rules: A work order cannot close before it opened (Phase I rule). |
| closed_date | DATE | Yes | CK ck_work_orders_closed_date<br>CK ck_work_orders_status_closed_date | Date the work order was closed. Never before opened_date; filled exactly when the status is Closed. Rules: A work order cannot close before it opened (Phase I rule). The closing date exists exactly when the work order is Closed; reopening clears it. |
| status | VARCHAR2(15) | No | CK ck_work_orders_status<br>CK ck_work_orders_status_closed_date<br>CK ck_work_orders_reopen_reason<br>NOT NULL nn_work_orders_status<br>DEFAULT 'Open' | Open, Closed or Reopened. Starts as Open. Rules: The work order life cycle. The closing date exists exactly when the work order is Closed; reopening clears it. A reopened work order must explain why. |
| reopen_reason | VARCHAR2(500) | Yes | CK ck_work_orders_reopen_reason | Why the work order was reopened after a failed repair. Required when the status is Reopened. Rules: A reopened work order must explain why. |

### MAINTENANCE_RECORDS

**Purpose:** Stores one repair attempt on a work order (Phase I steps 11 and 12).

**Normalization (3NF):** In 3NF: every column depends on maintenance_id. Child of WORK_ORDERS so attempt history is kept (repeating group removed from the work order).

**Keys:** Surrogate key maintenance_id: attempts have no natural identifier.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| maintenance_id | NUMBER(10) | No | PK pk_maintenance_records<br>NOT NULL nn_maintenance_records_maintenance_id<br>IDENTITY (generated always) | Surrogate identifier of the attempt. |
| work_order_id | NUMBER(10) | No | FK fk_maintenance_records_work_orders → WORK_ORDERS<br>NOT NULL nn_maintenance_records_work_order_id | Work order the attempt belongs to. Mandatory. |
| verification_inspection_id | NUMBER(10) | Yes | FK fk_maintenance_records_inspections → INSPECTIONS | Inspection that verified this attempt. Optional until verified. |
| attempt_date | DATE | No | NOT NULL nn_maintenance_records_attempt_date<br>DEFAULT SYSDATE | Date of the attempt. Defaults to today. |
| work_performed | VARCHAR2(500) | No | NOT NULL nn_maintenance_records_work_performed | What the technician did. Required for the repair history. |
| parts_used | VARCHAR2(300) | Yes | — | Parts used, if any. |
| reported_outcome | VARCHAR2(15) | No | CK ck_maintenance_records_reported_outcome<br>NOT NULL nn_maintenance_records_reported_outcome | Repaired or Not repaired, as reported by the technician. Rules: The two outcomes a technician can report. |
| verified_result | VARCHAR2(15) | Yes | CK ck_maintenance_records_verified_result | Working or Not working, as found by the inspector. Empty until verified. Rules: The two results an inspector can find. |

### AUDIT_LOG

**Purpose:** Stores one row for each insert, update or delete on the key tables, written by audit triggers (Phase VI).

**Normalization (3NF):** In 3NF: every column depends on audit_id. Old and new values are stored as text on purpose so one table can log any table.

**Keys:** Surrogate key audit_id, larger than the others because a log grows fastest.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| audit_id | NUMBER(12) | No | PK pk_audit_log<br>NOT NULL nn_audit_log_audit_id<br>IDENTITY (generated always) | Surrogate identifier of the log entry. |
| changed_by | NUMBER(10) | Yes | FK fk_audit_log_app_users → APP_USERS | User who made the change. Optional: scheduled jobs have no user. |
| table_name | VARCHAR2(128) | No | NOT NULL nn_audit_log_table_name | Table that was changed. |
| record_key | VARCHAR2(100) | No | NOT NULL nn_audit_log_record_key | Key of the changed row, as text. |
| action | VARCHAR2(10) | No | CK ck_audit_log_action<br>NOT NULL nn_audit_log_action | INSERT, UPDATE or DELETE. Rules: The three logged operations. |
| changed_at | DATE | No | NOT NULL nn_audit_log_changed_at<br>DEFAULT SYSDATE | Date and time of the change. Defaults to now. |
| old_values | VARCHAR2(4000) | Yes | — | Values before the change (empty for inserts). |
| new_values | VARCHAR2(4000) | Yes | — | Values after the change (empty for deletes). |

## 3. Indexes

All indexes are stored in `aquawatch_idx`, including the indexes Oracle creates for primary and unique constraints (`USING INDEX TABLESPACE aquawatch_idx`).

| Index | Table | Columns | Type | Justification |
|---|---|---|---|---|
| idx_water_points_village_id | WATER_POINTS | village_id | Single column | FK to VILLAGES: joins from location to water points and the delete check on VILLAGES. |
| idx_water_points_technology_id | WATER_POINTS | technology_id | Single column | FK to TECHNOLOGIES: technology summaries and the delete check. |
| idx_water_points_current_status | WATER_POINTS | current_status | Single column | WHERE: the coordinator lists water points that need maintenance. |
| idx_survey_observations_observation_date | SURVEY_OBSERVATIONS | observation_date | Single column | WHERE and ORDER BY: date-range reports and the latest visit per water point. |
| idx_water_quality_results_test_id | WATER_QUALITY_RESULTS | test_id | Single column | FK to WATER_QUALITY_TESTS: results per test (the observation_id side is covered by the primary key). |
| idx_villages_cell_id_upper_name | VILLAGES | cell_id, UPPER(village_name) | Unique, composite, function-based | Composite, unique and function-based: case-insensitive village search, and it blocks spelling variants such as Gatete/gatete in one cell. |
| idx_fault_reports_water_point_id_status | FAULT_REPORTS | water_point_id, status | Composite | Composite and FK to WATER_POINTS: open reports per water point (the duplicate-report check in step G1). |
| idx_fault_reports_registered_by | FAULT_REPORTS | registered_by | Single column | FK to APP_USERS: reports per user and the delete check. |
| idx_inspections_water_point_id | INSPECTIONS | water_point_id | Single column | FK to WATER_POINTS: inspection history of a water point. |
| idx_inspections_fault_report_id | INSPECTIONS | fault_report_id | Single column | FK to FAULT_REPORTS: inspections of a report; makes ON DELETE SET NULL fast. |
| idx_inspections_inspector_id | INSPECTIONS | inspector_id | Single column | FK to APP_USERS: an inspector's schedule. |
| idx_inspections_status_planned_date | INSPECTIONS | status, planned_date | Composite | Composite, WHERE and ORDER BY: scheduled and overdue inspection lists. |
| idx_work_orders_fault_report_id | WORK_ORDERS | fault_report_id | Single column | FK to FAULT_REPORTS: the work orders of a report. |
| idx_work_orders_technician_id | WORK_ORDERS | technician_id | Single column | FK to TECHNICIANS: a technician's workload. |
| idx_maintenance_records_work_order_id | MAINTENANCE_RECORDS | work_order_id | Single column | FK to WORK_ORDERS: attempts per work order; makes ON DELETE CASCADE fast. |
| idx_maintenance_records_verification_inspection_id | MAINTENANCE_RECORDS | verification_inspection_id | Single column | FK to INSPECTIONS: finds the attempt a verification belongs to; makes ON DELETE SET NULL fast. |
| idx_audit_log_changed_by | AUDIT_LOG | changed_by | Single column | FK to APP_USERS: audit trail per user. |

Foreign keys covered by the leading column of a constraint index (so no second index is needed):

| Table.column | Covered by |
|---|---|
| SECTORS.district_id | uq_sectors_district_id_sector_name |
| CELLS.sector_id | uq_cells_sector_id_cell_name |
| VILLAGES.cell_id | uq_villages_cell_id_village_name |
| SURVEY_OBSERVATIONS.water_point_id | uq_survey_observations_water_point_id_observation_date |
| WATER_QUALITY_RESULTS.observation_id | pk_water_quality_results |

The execution plan before and after an index is in `queries/execution_plan.sql`.

## 4. Views

| View | Kind | What it is for |
|---|---|---|
| vw_water_point_overview | Reporting view (joins 7 tables) | One readable row per water point: district, sector, cell, village, technology, latest survey visit, and the calculated service score and level. |
| vw_district_summary | Summary view (GROUP BY) | Totals per district: water points, improved share, people served and condition counts, for the manager and the dashboard. |
| vw_service_level_summary | Summary view (GROUP BY on two columns) | Water points and people served per district and service level. |
| vw_water_quality_summary | Reporting and summary view (joins 6 tables) | Test results per district and test: how many were tested and how many met the standard. |
| vw_water_points_map | Protected view, WITH READ ONLY | Location, status and service level of every water point for the Streamlit map. Read-only because the app only shows data; changes go through PL/SQL procedures. |
| vw_open_fault_reports | Protected view, WITH CHECK OPTION | The coordinator's list of fault reports that are not closed. WITH CHECK OPTION stops an update through the view from moving a row out of the view (for example closing it), so closing must go through the proper procedure. |

The views are created in `database/ddl/04_views.sql` and queried in `queries/view_queries.sql`.

## 5. Values calculated instead of stored

| Value | Rule observed in the data | Where it is calculated |
|---|---|---|
| Service score | Sum of eight 1/0 values: technology is improved, source is protected, meets users standard, out of service one day or less per month, water available on visit, meets quantity standard, meets quality standard, good overall condition. A missing value counts as 0. Matches the source in 2,061 of 2,061 rows. | `vw_water_point_overview` now; a PL/SQL function in Phase V |
| Service level | 0 No Improved System; 1 and 2 Inadequate; 3 to 5 Basic; 6 and 7 Intermediate; 8 High. Score 2 never occurs in the data, so where Inadequate ends is an assumption to confirm. | `vw_water_point_overview` now; a PL/SQL function in Phase V |
