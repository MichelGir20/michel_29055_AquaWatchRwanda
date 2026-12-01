# Data dictionary

Logical design for Phase IV. Data types and sizes are added in Phase IV. "Required" means the column must have a value; "Unique" means no two rows may share the value. Source names refer to the raw columns in `data/raw/wfp-rwanda-621f8339.xlsx`; "System" means AquaWatch creates the value. The ERD is `erd.png`.

## 1. Tables and columns

### Tables from the raw dataset

#### DISTRICTS

One row per district in the survey.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| district_id | Surrogate identifier of the district | Yes | Yes | PK | System |
| district_name | Name of the district (Gicumbi, Kicukiro, Rulindo) | Yes | Yes |  | Geo Level 2 |

#### SECTORS

One row per sector. A sector belongs to one district.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| sector_id | Surrogate identifier of the sector | Yes | Yes | PK | System |
| district_id | District that contains the sector | Yes | No | FK to DISTRICTS | Geo Level 2 |
| sector_name | Name of the sector | Yes | Yes, together with district_id |  | Geo Level 3 |

#### CELLS

One row per cell. A cell belongs to one sector. The same cell name can occur in several sectors.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| cell_id | Surrogate identifier of the cell | Yes | Yes | PK | System |
| sector_id | Sector that contains the cell | Yes | No | FK to SECTORS | Geo Level 3 |
| cell_name | Name of the cell | Yes | Yes, together with sector_id |  | Geo Level 4 |

#### VILLAGES

One row per village. A village belongs to one cell. The same village name can occur in several cells.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| village_id | Surrogate identifier of the village | Yes | Yes | PK | System |
| cell_id | Cell that contains the village | Yes | No | FK to CELLS | Geo Level 4 |
| village_name | Name of the village | Yes | Yes, together with cell_id |  | Geo Level 5 |

#### TECHNOLOGIES

Types of water point technology. "Other (please specify)" exists once as improved and once as unimproved.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| technology_id | Surrogate identifier of the technology | Yes | Yes | PK | System |
| technology_name | Name of the technology, for example Public Tap or Protected Spring | Yes | Yes, together with is_improved |  | Tech Type Improved or UnImproved |
| is_improved | Y if the technology counts as an improved source, N if not | Yes | No |  | Which tech column was filled |

#### WATER_POINTS

One row per physical water point. Holds facts that do not change between surveys, plus the status AquaWatch maintains.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| water_point_id | Source identifier of the water point (Unique ID) | Yes | Yes | PK | Unique ID |
| village_id | Village where the water point is | Yes | No | FK to VILLAGES | Geo Level 2 to 5 |
| technology_id | Technology of the water point | Yes | No | FK to TECHNOLOGIES | Tech Type Improved or UnImproved |
| supply_type | Piped System or Handpump; says which quantity measure applies | No | No |  | Piped or handpump? |
| latitude | Latitude in decimal degrees | Yes | No |  | Latitude |
| longitude | Longitude in decimal degrees | Yes | No |  | Longitude |
| elevation_m | Height above sea level in metres | No | No |  | Elevation |
| current_status | Current status kept by AquaWatch: Functional, Needs maintenance or Unknown. Starts from the latest observation (good overall condition Y, N or missing) and changes with inspections and closed work orders | Yes | No |  | System (initial value from good_overall_condition) |
| is_active | Y while the water point is in service, N once decommissioned; used to reject fault reports for decommissioned points | Yes | No |  | System (default Y) |
| next_inspection_date | Date the next inspection is due; set when an inspection is saved | No | No |  | System |

#### SURVEY_OBSERVATIONS

One row per water point per survey visit. Holds the date and the indicators recorded at the visit.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| observation_id | Surrogate identifier of the visit | Yes | Yes | PK | System |
| water_point_id | Water point that was visited | Yes | No | FK to WATER_POINTS | Unique ID |
| observation_date | Date and time of the visit | Yes | Yes, together with water_point_id |  | Date |
| users_served | Number of people using the water point | Yes | No |  | # of Users |
| functional_over_3_months | Y if the water point has not been out of service for more than 3 months | No | No |  | Water point is Functional or not greater than 3 months without service |
| source_protected | Y if the source is protected | No | No |  | Protected Water Source |
| meets_users_standard | Y if the number of users meets the standard (300 or fewer) | No | No |  | # of Users Meets Standards |
| out_of_service_or_broken | Out-of-service or breakdown answer, recorded as 1/0 in the source (meaning of each value to confirm) | No | No |  | Water Point/System Out Of Service Or Broken? |
| broken_once_per_month_or_less | Y if breakdowns are no more than once a month; asked only when the point was out of service | No | No |  | Number Of Times Broken ... Once Per Month Or Less |
| broken_one_day_or_less | Y if breakdowns last a day or less; asked only when the point was out of service | No | No |  | Days Broken ... One Day Or Less |
| out_of_service_one_day_or_less_per_month | Y if out of service for one day or less per month in the last year | No | No |  | Out Of Service For One Day Or Less Per Month |
| water_available_on_visit | Y if water was available on the day of the visit | No | No |  | Water Available On Day Of Visit |
| seconds_to_fill_20l | Seconds to fill a 20-litre container (flow measure) | No | No |  | Seconds to fill 20 liters |
| liters_per_person_per_day | Litres per person per day; piped systems only | No | No |  | Liters per person per day |
| meets_quantity_standard | Y if the quantity of water meets the standard | No | No |  | Water Quantity Meets Standards |
| meets_quality_standard | Y if the water quality meets the standard, as recorded by the source | No | No |  | Water Quality Meets Standards |
| good_overall_condition | Y if the water point is in good overall condition and functioning | No | No |  | In Good Overall Condition and Functioning |

#### WATER_QUALITY_TESTS

The list of water-quality tests.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| test_id | Surrogate identifier of the test | Yes | Yes | PK | System |
| test_name | E. coli, Residual chlorine, Bacteria or Other contaminant of concern | Yes | Yes |  | Names of the 4 test columns |

#### WATER_QUALITY_RESULTS

Junction table: one result per survey visit and test.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| observation_id | Visit on which the test was recorded | Yes | Yes, with test_id | PK, FK to SURVEY_OBSERVATIONS | Unique ID |
| test_id | Test that was recorded | Yes | Yes, with observation_id | PK, FK to WATER_QUALITY_TESTS | Column name |
| meets_standard | Y if the water meets the standard for this test | Yes | No |  | E Coli, Residual Chlorine, Bacteria, Other Contaminant columns |

Only 1,680 of 2,061 visits have results; in the source every result is 1.

### Tables from the Phase I business process

These tables have no raw columns. AquaWatch fills them after loading. Names and statuses are provisional and follow `docs/business_process/`.

#### APP_USERS

People who use the AquaWatch app.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| user_id | Surrogate identifier of the user | Yes | Yes | PK | System |
| username | Login name | Yes | Yes |  | System |
| full_name | Full name of the user | Yes | No |  | System |
| role | Coordinator, Inspector, Technician or Manager | Yes | No |  | System |
| is_active | Y while the account is in use | Yes | No |  | System |

#### TECHNICIANS

Technicians who carry out repairs.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| technician_id | Surrogate identifier of the technician | Yes | Yes | PK | System |
| technician_name | Full name | Yes | No |  | System |
| employer_type | District or Contracted | Yes | No |  | System |
| phone | Contact number | No | No |  | System |
| is_active | Y while the technician is available | Yes | No |  | System |

#### FAULT_REPORTS

One row per fault reported to the District WASH Office (steps 2 to 4 and 15 of the process).

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| fault_report_id | Surrogate identifier of the report | Yes | Yes | PK | Phase I process (created by AquaWatch) |
| water_point_id | Water point the fault concerns | Yes | No | FK to WATER_POINTS | Phase I process (created by AquaWatch) |
| registered_by | User who registered the report | Yes | No | FK to APP_USERS | Phase I process (created by AquaWatch) |
| reported_date | Date the fault was reported | Yes | No |  | Phase I process (created by AquaWatch) |
| description | What the reporter says is wrong | Yes | No |  | Phase I process (created by AquaWatch) |
| reporter_role | Community representative or Caretaker | Yes | No |  | Phase I process (created by AquaWatch) |
| priority_class | Critical, High, Medium or Low; set by the priority calculation (steps 6 to 8) | No | No |  | Phase I process (created by AquaWatch) |
| status | Open, Awaiting assignment, In progress or Closed | Yes | No |  | Phase I process (created by AquaWatch) |
| closed_date | Date the report was closed | No | No |  | Phase I process (created by AquaWatch) |
| outcome | Result recorded when the report is closed | No | No |  | Phase I process (created by AquaWatch) |

#### INSPECTIONS

One row per scheduled, routine or verification inspection (steps 4, 5 and 12).

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| inspection_id | Surrogate identifier of the inspection | Yes | Yes | PK | Phase I process (created by AquaWatch) |
| water_point_id | Water point inspected | Yes | No | FK to WATER_POINTS | Phase I process (created by AquaWatch) |
| fault_report_id | Fault report that triggered the inspection; empty for routine inspections from the overdue check | No | No | FK to FAULT_REPORTS | Phase I process (created by AquaWatch) |
| inspector_id | Inspector assigned | Yes | No | FK to APP_USERS | Phase I process (created by AquaWatch) |
| inspection_type | Routine, Fault or Verification | Yes | No |  | Phase I process (created by AquaWatch) |
| planned_date | Date the inspection is planned | Yes | No |  | Phase I process (created by AquaWatch) |
| actual_date | Date the inspection took place; empty while Scheduled | No | No |  | Phase I process (created by AquaWatch) |
| status | Scheduled, Completed or Cancelled | Yes | No |  | Phase I process (created by AquaWatch) |
| condition_found | Condition recorded on site | No | No |  | Phase I process (created by AquaWatch) |
| notes | Free-text observations | No | No |  | Phase I process (created by AquaWatch) |

#### WORK_ORDERS

One row per authorised repair job (steps 10, 13 and 14).

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| work_order_id | Surrogate identifier of the work order | Yes | Yes | PK | Phase I process (created by AquaWatch) |
| fault_report_id | Fault report the job answers | Yes | No | FK to FAULT_REPORTS | Phase I process (created by AquaWatch) |
| technician_id | Technician assigned | Yes | No | FK to TECHNICIANS | Phase I process (created by AquaWatch) |
| opened_date | Date the work order was opened | Yes | No |  | Phase I process (created by AquaWatch) |
| closed_date | Date the work order was closed; never earlier than opened_date | No | No |  | Phase I process (created by AquaWatch) |
| status | Open, Closed or Reopened | Yes | No |  | Phase I process (created by AquaWatch) |
| reopen_reason | Why the work order was reopened after a failed repair | No | No |  | Phase I process (created by AquaWatch) |

#### MAINTENANCE_RECORDS

One row per repair attempt on a work order (steps 11 and 12). A work order can have several attempts.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| maintenance_id | Surrogate identifier of the attempt | Yes | Yes | PK | Phase I process (created by AquaWatch) |
| work_order_id | Work order the attempt belongs to | Yes | No | FK to WORK_ORDERS | Phase I process (created by AquaWatch) |
| verification_inspection_id | Inspection that verified this attempt; empty until verified | No | No | FK to INSPECTIONS | Phase I process (created by AquaWatch) |
| attempt_date | Date of the repair attempt | Yes | No |  | Phase I process (created by AquaWatch) |
| work_performed | What the technician did | Yes | No |  | Phase I process (created by AquaWatch) |
| parts_used | Parts used, if any | No | No |  | Phase I process (created by AquaWatch) |
| reported_outcome | Repaired or Not repaired, as reported by the technician | Yes | No |  | Phase I process (created by AquaWatch) |
| verified_result | Working or Not working, as found by the inspector | No | No |  | Phase I process (created by AquaWatch) |

#### AUDIT_LOG

One row per insert, update or delete on the key tables, written by audit triggers.

| Column | Meaning | Required | Unique | Key | Source |
|---|---|---|---|---|---|
| audit_id | Surrogate identifier of the log entry | Yes | Yes | PK | Phase I process (created by AquaWatch) |
| changed_by | User who made the change; empty for scheduled jobs | No | No | FK to APP_USERS | Phase I process (created by AquaWatch) |
| table_name | Table that was changed | Yes | No |  | Phase I process (created by AquaWatch) |
| record_key | Key of the changed row | Yes | No |  | Phase I process (created by AquaWatch) |
| action | INSERT, UPDATE or DELETE | Yes | No |  | Phase I process (created by AquaWatch) |
| changed_at | Date and time of the change | Yes | No |  | Phase I process (created by AquaWatch) |
| old_values | Values before the change | No | No |  | Phase I process (created by AquaWatch) |
| new_values | Values after the change | No | No |  | Phase I process (created by AquaWatch) |

## 2. Relationships (crow's foot, as drawn in `erd.png`)

| Parent | Child | Meaning | Cardinality and optionality |
|---|---|---|---|
| DISTRICTS | SECTORS | one district has many sectors; each sector has exactly one district | 1 : N, mandatory |
| SECTORS | CELLS | one sector has many cells; each cell has exactly one sector | 1 : N, mandatory |
| CELLS | VILLAGES | one cell has many villages; each village has exactly one cell | 1 : N, mandatory |
| VILLAGES | WATER_POINTS | one village has zero or many water points; each water point is in exactly one village | 1 : N, mandatory |
| TECHNOLOGIES | WATER_POINTS | one technology is used by zero or many water points; a water point has one technology | 1 : N, mandatory |
| WATER_POINTS | SURVEY_OBSERVATIONS | one water point has zero or many visits; each visit is for exactly one water point | 1 : N, mandatory |
| SURVEY_OBSERVATIONS | WATER_QUALITY_RESULTS | one visit has zero or many test results | 1 : N, mandatory |
| WATER_QUALITY_TESTS | WATER_QUALITY_RESULTS | one test appears in zero or many results. Together with the line above this resolves the many-to-many link between visits and tests | 1 : N, mandatory |
| WATER_POINTS | FAULT_REPORTS | one water point has zero or many fault reports | 1 : N, mandatory |
| WATER_POINTS | INSPECTIONS | one water point has zero or many inspections | 1 : N, mandatory |
| FAULT_REPORTS | INSPECTIONS | one fault report has zero or many inspections; an inspection may have no fault report (routine inspection) | 1 : N, optional on the inspection side |
| FAULT_REPORTS | WORK_ORDERS | one fault report has zero or many work orders | 1 : N, mandatory |
| TECHNICIANS | WORK_ORDERS | one technician has zero or many work orders | 1 : N, mandatory |
| WORK_ORDERS | MAINTENANCE_RECORDS | one work order has zero or many repair attempts | 1 : N, mandatory |
| INSPECTIONS | MAINTENANCE_RECORDS | one verification inspection relates to zero or many attempts; an attempt may not be verified yet | 1 : N, optional on the attempt side |
| APP_USERS | FAULT_REPORTS | one user registers zero or many reports | 1 : N, mandatory |
| APP_USERS | INSPECTIONS | one user is inspector on zero or many inspections | 1 : N, mandatory |
| APP_USERS | AUDIT_LOG | one user causes zero or many log entries; scheduled jobs have no user | 1 : N, optional on the log side |

## 3. Values calculated instead of stored

These raw columns are dropped because they can be calculated from stored columns (evidence in `normalization.md`). They become PL/SQL functions in Phase V.

| Value | Rule observed in the data |
|---|---|
| Service score | Sum of eight values, each 1 or 0: technology is improved, source is protected, meets users standard, out of service one day or less per month, water available on visit, meets quantity standard, meets quality standard, good overall condition. A missing value counts as 0. Matches the source in 2,061 of 2,061 rows. |
| Service level | By score: 0 = No Improved System, 1 = Inadequate, 3 to 5 = Basic, 6 or 7 = Intermediate, 8 = High. Score 2 never occurs in the data, so where Inadequate ends (1 only, or 1 and 2) is an assumption to confirm. |
| Users standard (checked, not used) | Source flag is 1 when users_served is 300 or fewer, in all 1,980 rows that have the flag. |
| Quantity standard (checked, not used) | Handpumps: 20 litres in 120 seconds or less. Piped systems: about 20 litres per person per day or more (the data separates 19.5 from 21.9, so 20 is an estimate). |
| Other contaminant of concern | Yes exactly when the four test results exist. |
