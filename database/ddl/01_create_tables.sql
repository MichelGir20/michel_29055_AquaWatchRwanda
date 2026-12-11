-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 01_create_tables.sql
-- Purpose     : Task 3 - create the 16 tables in the data tablespace, parent tables first, with named NOT NULL and DEFAULT
-- Run as      : michel_admin, connected to the PDB wed_29055_michel_aquawatch_db
-- Course      : INSY 8311 Database Development with PL/SQL, Phase IV
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 220
SET PAGESIZE 200
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- Safety check: this script must run as MICHEL_ADMIN inside the project PDB, not in the CDB root.
BEGIN
  IF NOT REGEXP_LIKE(SYS_CONTEXT('USERENV','CON_NAME'), '_29055_michel_aquawatch_db$', 'i')
     OR SYS_CONTEXT('USERENV','SESSION_USER') <> 'MICHEL_ADMIN' THEN
    RAISE_APPLICATION_ERROR(-20100, 'Connect as michel_admin to the PDB wed_29055_michel_aquawatch_db first.');
  END IF;
END;
/

-- To start again, drop in this order (children first):
--   DROP TABLE audit_log, maintenance_records, work_orders, inspections, fault_reports, technicians, app_users,
--              water_quality_results, water_quality_tests, survey_observations, water_points, technologies,
--              villages, cells, sectors, districts CASCADE CONSTRAINTS PURGE;

CREATE TABLE districts (
  district_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_districts_district_id NOT NULL,
  district_name VARCHAR2(30) CONSTRAINT nn_districts_district_name NOT NULL
) TABLESPACE aquawatch_data;

CREATE TABLE sectors (
  sector_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_sectors_sector_id NOT NULL,
  district_id NUMBER(10) CONSTRAINT nn_sectors_district_id NOT NULL,
  sector_name VARCHAR2(40) CONSTRAINT nn_sectors_sector_name NOT NULL
) TABLESPACE aquawatch_data;

CREATE TABLE cells (
  cell_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_cells_cell_id NOT NULL,
  sector_id NUMBER(10) CONSTRAINT nn_cells_sector_id NOT NULL,
  cell_name VARCHAR2(40) CONSTRAINT nn_cells_cell_name NOT NULL
) TABLESPACE aquawatch_data;

CREATE TABLE villages (
  village_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_villages_village_id NOT NULL,
  cell_id NUMBER(10) CONSTRAINT nn_villages_cell_id NOT NULL,
  village_name VARCHAR2(60) CONSTRAINT nn_villages_village_name NOT NULL
) TABLESPACE aquawatch_data;

CREATE TABLE technologies (
  technology_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_technologies_technology_id NOT NULL,
  technology_name VARCHAR2(80) CONSTRAINT nn_technologies_technology_name NOT NULL,
  is_improved CHAR(1) CONSTRAINT nn_technologies_is_improved NOT NULL
) TABLESPACE aquawatch_data;

CREATE TABLE water_points (
  water_point_id VARCHAR2(40) CONSTRAINT nn_water_points_water_point_id NOT NULL,
  village_id NUMBER(10) CONSTRAINT nn_water_points_village_id NOT NULL,
  technology_id NUMBER(10) CONSTRAINT nn_water_points_technology_id NOT NULL,
  supply_type VARCHAR2(20),
  latitude NUMBER(10,7) CONSTRAINT nn_water_points_latitude NOT NULL,
  longitude NUMBER(10,7) CONSTRAINT nn_water_points_longitude NOT NULL,
  elevation_m NUMBER(8,2),
  current_status VARCHAR2(20) DEFAULT 'Unknown' CONSTRAINT nn_water_points_current_status NOT NULL,
  is_active CHAR(1) DEFAULT 'Y' CONSTRAINT nn_water_points_is_active NOT NULL,
  next_inspection_date DATE
) TABLESPACE aquawatch_data;

CREATE TABLE survey_observations (
  observation_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_survey_observations_observation_id NOT NULL,
  water_point_id VARCHAR2(40) CONSTRAINT nn_survey_observations_water_point_id NOT NULL,
  observation_date DATE CONSTRAINT nn_survey_observations_observation_date NOT NULL,
  users_served NUMBER(7) CONSTRAINT nn_survey_observations_users_served NOT NULL,
  functional_over_3_months CHAR(1),
  source_protected CHAR(1),
  meets_users_standard CHAR(1),
  out_of_service_or_broken CHAR(1),
  broken_once_per_month_or_less CHAR(1),
  broken_one_day_or_less CHAR(1),
  out_of_service_one_day_or_less_per_month CHAR(1),
  water_available_on_visit CHAR(1),
  seconds_to_fill_20l NUMBER(8,3),
  liters_per_person_per_day NUMBER(10,2),
  meets_quantity_standard CHAR(1),
  meets_quality_standard CHAR(1),
  good_overall_condition CHAR(1)
) TABLESPACE aquawatch_data;

CREATE TABLE water_quality_tests (
  test_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_water_quality_tests_test_id NOT NULL,
  test_name VARCHAR2(40) CONSTRAINT nn_water_quality_tests_test_name NOT NULL
) TABLESPACE aquawatch_data;

CREATE TABLE water_quality_results (
  observation_id NUMBER(10) CONSTRAINT nn_water_quality_results_observation_id NOT NULL,
  test_id NUMBER(10) CONSTRAINT nn_water_quality_results_test_id NOT NULL,
  meets_standard CHAR(1) CONSTRAINT nn_water_quality_results_meets_standard NOT NULL
) TABLESPACE aquawatch_data;

CREATE TABLE app_users (
  user_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_app_users_user_id NOT NULL,
  username VARCHAR2(30) CONSTRAINT nn_app_users_username NOT NULL,
  full_name VARCHAR2(80) CONSTRAINT nn_app_users_full_name NOT NULL,
  role VARCHAR2(20) CONSTRAINT nn_app_users_role NOT NULL,
  is_active CHAR(1) DEFAULT 'Y' CONSTRAINT nn_app_users_is_active NOT NULL
) TABLESPACE aquawatch_data;

CREATE TABLE technicians (
  technician_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_technicians_technician_id NOT NULL,
  technician_name VARCHAR2(80) CONSTRAINT nn_technicians_technician_name NOT NULL,
  employer_type VARCHAR2(20) CONSTRAINT nn_technicians_employer_type NOT NULL,
  phone VARCHAR2(20),
  is_active CHAR(1) DEFAULT 'Y' CONSTRAINT nn_technicians_is_active NOT NULL
) TABLESPACE aquawatch_data;

CREATE TABLE fault_reports (
  fault_report_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_fault_reports_fault_report_id NOT NULL,
  water_point_id VARCHAR2(40) CONSTRAINT nn_fault_reports_water_point_id NOT NULL,
  registered_by NUMBER(10) CONSTRAINT nn_fault_reports_registered_by NOT NULL,
  reported_date DATE DEFAULT SYSDATE CONSTRAINT nn_fault_reports_reported_date NOT NULL,
  description VARCHAR2(500) CONSTRAINT nn_fault_reports_description NOT NULL,
  reporter_role VARCHAR2(30) CONSTRAINT nn_fault_reports_reporter_role NOT NULL,
  priority_class VARCHAR2(10),
  status VARCHAR2(25) DEFAULT 'Open' CONSTRAINT nn_fault_reports_status NOT NULL,
  closed_date DATE,
  outcome VARCHAR2(500)
) TABLESPACE aquawatch_data;

CREATE TABLE inspections (
  inspection_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_inspections_inspection_id NOT NULL,
  water_point_id VARCHAR2(40) CONSTRAINT nn_inspections_water_point_id NOT NULL,
  fault_report_id NUMBER(10),
  inspector_id NUMBER(10) CONSTRAINT nn_inspections_inspector_id NOT NULL,
  inspection_type VARCHAR2(15) CONSTRAINT nn_inspections_inspection_type NOT NULL,
  planned_date DATE CONSTRAINT nn_inspections_planned_date NOT NULL,
  actual_date DATE,
  status VARCHAR2(15) DEFAULT 'Scheduled' CONSTRAINT nn_inspections_status NOT NULL,
  condition_found VARCHAR2(200),
  notes VARCHAR2(1000)
) TABLESPACE aquawatch_data;

CREATE TABLE work_orders (
  work_order_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_work_orders_work_order_id NOT NULL,
  fault_report_id NUMBER(10) CONSTRAINT nn_work_orders_fault_report_id NOT NULL,
  technician_id NUMBER(10) CONSTRAINT nn_work_orders_technician_id NOT NULL,
  opened_date DATE DEFAULT SYSDATE CONSTRAINT nn_work_orders_opened_date NOT NULL,
  closed_date DATE,
  status VARCHAR2(15) DEFAULT 'Open' CONSTRAINT nn_work_orders_status NOT NULL,
  reopen_reason VARCHAR2(500)
) TABLESPACE aquawatch_data;

CREATE TABLE maintenance_records (
  maintenance_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_maintenance_records_maintenance_id NOT NULL,
  work_order_id NUMBER(10) CONSTRAINT nn_maintenance_records_work_order_id NOT NULL,
  verification_inspection_id NUMBER(10),
  attempt_date DATE DEFAULT SYSDATE CONSTRAINT nn_maintenance_records_attempt_date NOT NULL,
  work_performed VARCHAR2(500) CONSTRAINT nn_maintenance_records_work_performed NOT NULL,
  parts_used VARCHAR2(300),
  reported_outcome VARCHAR2(15) CONSTRAINT nn_maintenance_records_reported_outcome NOT NULL,
  verified_result VARCHAR2(15)
) TABLESPACE aquawatch_data;

CREATE TABLE audit_log (
  audit_id NUMBER(12) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_audit_log_audit_id NOT NULL,
  changed_by NUMBER(10),
  table_name VARCHAR2(128) CONSTRAINT nn_audit_log_table_name NOT NULL,
  record_key VARCHAR2(100) CONSTRAINT nn_audit_log_record_key NOT NULL,
  action VARCHAR2(10) CONSTRAINT nn_audit_log_action NOT NULL,
  changed_at DATE DEFAULT SYSDATE CONSTRAINT nn_audit_log_changed_at NOT NULL,
  old_values VARCHAR2(4000),
  new_values VARCHAR2(4000)
) TABLESPACE aquawatch_data;

-- Table and column comments: the Why / description of the data dictionary, stored in Oracle itself.
COMMENT ON TABLE districts IS 'Stores each district covered by the survey (Gicumbi, Kicukiro, Rulindo). It is the top level of the location hierarchy.';
COMMENT ON COLUMN districts.district_id IS 'Surrogate identifier. Never changes, so child tables keep a stable link.';
COMMENT ON COLUMN districts.district_name IS 'Name of the district. Required and unique; the longest name in the data has 8 characters.';
COMMENT ON TABLE sectors IS 'Stores each sector. A sector belongs to exactly one district.';
COMMENT ON COLUMN sectors.sector_id IS 'Surrogate identifier of the sector.';
COMMENT ON COLUMN sectors.district_id IS 'District that contains the sector. Mandatory: a sector cannot float without a district.';
COMMENT ON COLUMN sectors.sector_name IS 'Name of the sector. Unique within its district; the data has 48 sectors.';
COMMENT ON TABLE cells IS 'Stores each cell. A cell belongs to exactly one sector.';
COMMENT ON COLUMN cells.cell_id IS 'Surrogate identifier of the cell.';
COMMENT ON COLUMN cells.sector_id IS 'Sector that contains the cell. Mandatory.';
COMMENT ON COLUMN cells.cell_name IS 'Name of the cell. Unique within its sector; the data has 220 cells.';
COMMENT ON TABLE villages IS 'Stores each village (the smallest location in the data). A village belongs to exactly one cell.';
COMMENT ON COLUMN villages.village_id IS 'Surrogate identifier of the village.';
COMMENT ON COLUMN villages.cell_id IS 'Cell that contains the village. Mandatory.';
COMMENT ON COLUMN villages.village_name IS 'Name of the village. Unique within its cell; the data has 870 villages.';
COMMENT ON TABLE technologies IS 'Stores the types of water point technology and whether each counts as improved.';
COMMENT ON COLUMN technologies.technology_id IS 'Surrogate identifier of the technology.';
COMMENT ON COLUMN technologies.technology_name IS 'Name such as Public Tap or Protected Spring. The longest has 37 characters.';
COMMENT ON COLUMN technologies.is_improved IS 'Y if the technology is an improved source, N if not. It feeds the service score.';
COMMENT ON TABLE water_points IS 'Stores each physical water point. It holds facts that do not change from survey to survey, plus the status AquaWatch keeps up to date.';
COMMENT ON COLUMN water_points.water_point_id IS 'Source Unique ID. Natural key; the longest ID has 25 characters. Carries a neutral prefix after cleaning.';
COMMENT ON COLUMN water_points.village_id IS 'Village where the water point is. Mandatory because every record has a location.';
COMMENT ON COLUMN water_points.technology_id IS 'Technology of the water point. Mandatory: every loaded record has one.';
COMMENT ON COLUMN water_points.supply_type IS 'Piped System or Handpump; decides which water quantity measure applies. Optional: 4 unprotected springs have none.';
COMMENT ON COLUMN water_points.latitude IS 'Latitude in decimal degrees, kept to 7 decimals (about 1 cm). Used by the dashboard map.';
COMMENT ON COLUMN water_points.longitude IS 'Longitude in decimal degrees, kept to 7 decimals.';
COMMENT ON COLUMN water_points.elevation_m IS 'Height above sea level in metres. Optional: 14 records have none.';
COMMENT ON COLUMN water_points.current_status IS 'Status kept by AquaWatch (Functional, Needs maintenance, Unknown). Starts from the latest good overall condition and changes with inspections and closed work orders.';
COMMENT ON COLUMN water_points.is_active IS 'Y while in service, N once decommissioned. Lets the system reject fault reports for decommissioned points without deleting history.';
COMMENT ON COLUMN water_points.next_inspection_date IS 'Due date of the next inspection, set when an inspection is saved. Empty until the first inspection.';
COMMENT ON TABLE survey_observations IS 'Stores one survey visit to one water point: the date and the service indicators recorded that day.';
COMMENT ON COLUMN survey_observations.observation_id IS 'Surrogate identifier of the visit.';
COMMENT ON COLUMN survey_observations.water_point_id IS 'Water point that was visited. Mandatory.';
COMMENT ON COLUMN survey_observations.observation_date IS 'Date and time of the visit (converted from the Excel serial number). Required to order visits.';
COMMENT ON COLUMN survey_observations.users_served IS 'Number of people using the water point. Required in every record; the largest is 1,060.';
COMMENT ON COLUMN survey_observations.functional_over_3_months IS 'Y if the water point has not been out of service for more than 3 months. Optional: 104 records are marked N/A or No Data.';
COMMENT ON COLUMN survey_observations.source_protected IS 'Y if the source is protected. Optional because it was not asked for every record.';
COMMENT ON COLUMN survey_observations.meets_users_standard IS 'Y if the number of users meets the standard (300 or fewer). Kept as recorded; marked N/A in 81 records.';
COMMENT ON COLUMN survey_observations.out_of_service_or_broken IS 'Out-of-service or breakdown answer (meaning of Y and N to be confirmed with the source). Optional.';
COMMENT ON COLUMN survey_observations.broken_once_per_month_or_less IS 'Y if breakdowns happen at most once a month. Asked only when the point was out of service, so mostly empty by design.';
COMMENT ON COLUMN survey_observations.broken_one_day_or_less IS 'Y if breakdowns last a day or less. Asked only when the point was out of service.';
COMMENT ON COLUMN survey_observations.out_of_service_one_day_or_less_per_month IS 'Y if out of service for a day or less per month over the last year.';
COMMENT ON COLUMN survey_observations.water_available_on_visit IS 'Y if water was available on the day of the visit.';
COMMENT ON COLUMN survey_observations.seconds_to_fill_20l IS 'Seconds to fill a 20-litre container (flow measure). Optional; must be positive.';
COMMENT ON COLUMN survey_observations.liters_per_person_per_day IS 'Litres per person per day; piped systems only. Cannot be negative.';
COMMENT ON COLUMN survey_observations.meets_quantity_standard IS 'Y if the water quantity meets the standard.';
COMMENT ON COLUMN survey_observations.meets_quality_standard IS 'Y if the water quality meets the standard, as recorded by the source (N/A for 81 records, 77 of which have test results).';
COMMENT ON COLUMN survey_observations.good_overall_condition IS 'Y if the water point is in good overall condition and functioning. Main input for current_status and the service score.';
COMMENT ON TABLE water_quality_tests IS 'Stores the list of water-quality tests (E. coli, residual chlorine, bacteria, other contaminant).';
COMMENT ON COLUMN water_quality_tests.test_id IS 'Surrogate identifier of the test.';
COMMENT ON COLUMN water_quality_tests.test_name IS 'Name of the test. Required and unique.';
COMMENT ON TABLE water_quality_results IS 'Junction table: one result for each survey visit and test.';
COMMENT ON COLUMN water_quality_results.observation_id IS 'Visit on which the test was recorded. Part of the key.';
COMMENT ON COLUMN water_quality_results.test_id IS 'Test that was recorded. Part of the key.';
COMMENT ON COLUMN water_quality_results.meets_standard IS 'Y if the water meets the standard for this test. Required: a result without a verdict is meaningless.';
COMMENT ON TABLE app_users IS 'Stores the people who use the AquaWatch app (coordinator, inspector, technician, manager).';
COMMENT ON COLUMN app_users.user_id IS 'Surrogate identifier of the user.';
COMMENT ON COLUMN app_users.username IS 'Login name. Required and unique.';
COMMENT ON COLUMN app_users.full_name IS 'Full name shown in reports and on the audit trail.';
COMMENT ON COLUMN app_users.role IS 'Coordinator, Inspector, Technician or Manager; decides what the user may do (Phase V and VI rules).';
COMMENT ON COLUMN app_users.is_active IS 'Y while the account is in use. Users are deactivated, not deleted, to keep history intact.';
COMMENT ON TABLE technicians IS 'Stores the technicians who carry out repairs.';
COMMENT ON COLUMN technicians.technician_id IS 'Surrogate identifier of the technician.';
COMMENT ON COLUMN technicians.technician_name IS 'Full name of the technician.';
COMMENT ON COLUMN technicians.employer_type IS 'District (district employee) or Contracted (maintenance operator).';
COMMENT ON COLUMN technicians.phone IS 'Contact number. Optional; kept out of the public dashboard.';
COMMENT ON COLUMN technicians.is_active IS 'Y while the technician can be assigned.';
COMMENT ON TABLE fault_reports IS 'Stores each fault reported to the District WASH Office (Phase I steps 2 to 4 and 15).';
COMMENT ON COLUMN fault_reports.fault_report_id IS 'Surrogate identifier of the report.';
COMMENT ON COLUMN fault_reports.water_point_id IS 'Water point the fault concerns. Mandatory.';
COMMENT ON COLUMN fault_reports.registered_by IS 'User who registered the report; needed for accountability.';
COMMENT ON COLUMN fault_reports.reported_date IS 'Date the fault was reported. Defaults to today.';
COMMENT ON COLUMN fault_reports.description IS 'What the reporter says is wrong. Required so the inspector knows what to look for.';
COMMENT ON COLUMN fault_reports.reporter_role IS 'Community representative or Caretaker, as modeled in Phase I.';
COMMENT ON COLUMN fault_reports.priority_class IS 'Critical, High, Medium or Low. Empty until the priority calculation runs (Phase I steps 6 to 8).';
COMMENT ON COLUMN fault_reports.status IS 'Open, Awaiting assignment, In progress or Closed. Starts as Open.';
COMMENT ON COLUMN fault_reports.closed_date IS 'Date the report was closed. Must be filled exactly when the status is Closed and never be before reported_date.';
COMMENT ON COLUMN fault_reports.outcome IS 'Result recorded when the report is closed.';
COMMENT ON TABLE inspections IS 'Stores each scheduled, routine or verification inspection (Phase I steps 4, 5 and 12).';
COMMENT ON COLUMN inspections.inspection_id IS 'Surrogate identifier of the inspection.';
COMMENT ON COLUMN inspections.water_point_id IS 'Water point inspected. Mandatory.';
COMMENT ON COLUMN inspections.fault_report_id IS 'Fault report that triggered the inspection. Optional: routine inspections from the nightly overdue check have none.';
COMMENT ON COLUMN inspections.inspector_id IS 'User assigned as inspector. Mandatory.';
COMMENT ON COLUMN inspections.inspection_type IS 'Routine, Fault or Verification (Verification checks a repair).';
COMMENT ON COLUMN inspections.planned_date IS 'Date the inspection is planned; created when the coordinator schedules it.';
COMMENT ON COLUMN inspections.actual_date IS 'Date the inspection took place. Empty while Scheduled; required once Completed.';
COMMENT ON COLUMN inspections.status IS 'Scheduled, Completed or Cancelled. Starts as Scheduled.';
COMMENT ON COLUMN inspections.condition_found IS 'Condition recorded on site.';
COMMENT ON COLUMN inspections.notes IS 'Free-text observations from the inspector.';
COMMENT ON TABLE work_orders IS 'Stores each authorised repair job (Phase I steps 10, 13 and 14).';
COMMENT ON COLUMN work_orders.work_order_id IS 'Surrogate identifier of the work order.';
COMMENT ON COLUMN work_orders.fault_report_id IS 'Fault report the job answers. Mandatory.';
COMMENT ON COLUMN work_orders.technician_id IS 'Technician assigned. Mandatory.';
COMMENT ON COLUMN work_orders.opened_date IS 'Date the work order was opened. Defaults to today.';
COMMENT ON COLUMN work_orders.closed_date IS 'Date the work order was closed. Never before opened_date; filled exactly when the status is Closed.';
COMMENT ON COLUMN work_orders.status IS 'Open, Closed or Reopened. Starts as Open.';
COMMENT ON COLUMN work_orders.reopen_reason IS 'Why the work order was reopened after a failed repair. Required when the status is Reopened.';
COMMENT ON TABLE maintenance_records IS 'Stores one repair attempt on a work order (Phase I steps 11 and 12).';
COMMENT ON COLUMN maintenance_records.maintenance_id IS 'Surrogate identifier of the attempt.';
COMMENT ON COLUMN maintenance_records.work_order_id IS 'Work order the attempt belongs to. Mandatory.';
COMMENT ON COLUMN maintenance_records.verification_inspection_id IS 'Inspection that verified this attempt. Optional until verified.';
COMMENT ON COLUMN maintenance_records.attempt_date IS 'Date of the attempt. Defaults to today.';
COMMENT ON COLUMN maintenance_records.work_performed IS 'What the technician did. Required for the repair history.';
COMMENT ON COLUMN maintenance_records.parts_used IS 'Parts used, if any.';
COMMENT ON COLUMN maintenance_records.reported_outcome IS 'Repaired or Not repaired, as reported by the technician.';
COMMENT ON COLUMN maintenance_records.verified_result IS 'Working or Not working, as found by the inspector. Empty until verified.';
COMMENT ON TABLE audit_log IS 'Stores one row for each insert, update or delete on the key tables, written by audit triggers (Phase VI).';
COMMENT ON COLUMN audit_log.audit_id IS 'Surrogate identifier of the log entry.';
COMMENT ON COLUMN audit_log.changed_by IS 'User who made the change. Optional: scheduled jobs have no user.';
COMMENT ON COLUMN audit_log.table_name IS 'Table that was changed.';
COMMENT ON COLUMN audit_log.record_key IS 'Key of the changed row, as text.';
COMMENT ON COLUMN audit_log.action IS 'INSERT, UPDATE or DELETE.';
COMMENT ON COLUMN audit_log.changed_at IS 'Date and time of the change. Defaults to now.';
COMMENT ON COLUMN audit_log.old_values IS 'Values before the change (empty for inserts).';
COMMENT ON COLUMN audit_log.new_values IS 'Values after the change (empty for deletes).';

SELECT table_name, tablespace_name FROM user_tables WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG') ORDER BY table_name;
