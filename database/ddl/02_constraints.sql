-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 02_constraints.sql
-- Purpose     : Task 3 and 4 - add every PRIMARY KEY, UNIQUE, CHECK and FOREIGN KEY, named and ENABLED VALIDATED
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

-- Indexes created by PRIMARY KEY and UNIQUE constraints are stored in the index tablespace (aquawatch_idx).

-- 1. Primary keys
ALTER TABLE districts ADD CONSTRAINT pk_districts PRIMARY KEY (district_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE sectors ADD CONSTRAINT pk_sectors PRIMARY KEY (sector_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE cells ADD CONSTRAINT pk_cells PRIMARY KEY (cell_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE villages ADD CONSTRAINT pk_villages PRIMARY KEY (village_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE technologies ADD CONSTRAINT pk_technologies PRIMARY KEY (technology_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE water_points ADD CONSTRAINT pk_water_points PRIMARY KEY (water_point_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE survey_observations ADD CONSTRAINT pk_survey_observations PRIMARY KEY (observation_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE water_quality_tests ADD CONSTRAINT pk_water_quality_tests PRIMARY KEY (test_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE water_quality_results ADD CONSTRAINT pk_water_quality_results PRIMARY KEY (observation_id, test_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE app_users ADD CONSTRAINT pk_app_users PRIMARY KEY (user_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE technicians ADD CONSTRAINT pk_technicians PRIMARY KEY (technician_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE fault_reports ADD CONSTRAINT pk_fault_reports PRIMARY KEY (fault_report_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE inspections ADD CONSTRAINT pk_inspections PRIMARY KEY (inspection_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE work_orders ADD CONSTRAINT pk_work_orders PRIMARY KEY (work_order_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE maintenance_records ADD CONSTRAINT pk_maintenance_records PRIMARY KEY (maintenance_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;
ALTER TABLE audit_log ADD CONSTRAINT pk_audit_log PRIMARY KEY (audit_id) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;

-- 2. Unique constraints
ALTER TABLE districts ADD CONSTRAINT uq_districts_district_name UNIQUE (district_name) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;  -- No two districts share a name.
ALTER TABLE sectors ADD CONSTRAINT uq_sectors_district_id_sector_name UNIQUE (district_id, sector_name) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;  -- A sector name is unique only inside its district.
ALTER TABLE cells ADD CONSTRAINT uq_cells_sector_id_cell_name UNIQUE (sector_id, cell_name) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;  -- A cell name is unique only inside its sector (19 names are reused).
ALTER TABLE villages ADD CONSTRAINT uq_villages_cell_id_village_name UNIQUE (cell_id, village_name) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;  -- A village name is unique only inside its cell (103 names are reused).
ALTER TABLE technologies ADD CONSTRAINT uq_technologies_technology_name_is_improved UNIQUE (technology_name, is_improved) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;  -- The same name may exist once as improved and once as unimproved.
ALTER TABLE survey_observations ADD CONSTRAINT uq_survey_observations_water_point_id_observation_date UNIQUE (water_point_id, observation_date) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;  -- A water point cannot be recorded twice at the same moment.
ALTER TABLE water_quality_tests ADD CONSTRAINT uq_water_quality_tests_test_name UNIQUE (test_name) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;  -- A test is listed once.
ALTER TABLE app_users ADD CONSTRAINT uq_app_users_username UNIQUE (username) USING INDEX TABLESPACE aquawatch_idx ENABLE VALIDATE;  -- The login name identifies one user.

-- 3. Check constraints
ALTER TABLE districts ADD CONSTRAINT ck_districts_district_name CHECK (district_name = TRIM(district_name)) ENABLE VALIDATE;  -- Stops leading or trailing spaces, the data problem found in the raw file ("Unprotected Spring ").
ALTER TABLE sectors ADD CONSTRAINT ck_sectors_sector_name CHECK (sector_name = TRIM(sector_name)) ENABLE VALIDATE;  -- Stops leading or trailing spaces, the data problem found in the raw file ("Unprotected Spring ").
ALTER TABLE cells ADD CONSTRAINT ck_cells_cell_name CHECK (cell_name = TRIM(cell_name)) ENABLE VALIDATE;  -- Stops leading or trailing spaces, the data problem found in the raw file ("Unprotected Spring ").
ALTER TABLE villages ADD CONSTRAINT ck_villages_village_name CHECK (village_name = TRIM(village_name)) ENABLE VALIDATE;  -- Stops leading or trailing spaces, the data problem found in the raw file ("Unprotected Spring ").
ALTER TABLE technologies ADD CONSTRAINT ck_technologies_technology_name CHECK (technology_name = TRIM(technology_name)) ENABLE VALIDATE;  -- Stops leading or trailing spaces, the data problem found in the raw file ("Unprotected Spring ").
ALTER TABLE technologies ADD CONSTRAINT ck_technologies_is_improved CHECK (is_improved IN ('Y','N')) ENABLE VALIDATE;  -- Only Y or N.
ALTER TABLE water_points ADD CONSTRAINT ck_water_points_supply_type CHECK (supply_type IN ('Piped System','Handpump')) ENABLE VALIDATE;  -- The two values the source uses.
ALTER TABLE water_points ADD CONSTRAINT ck_water_points_latitude CHECK (latitude BETWEEN -3 AND -1) ENABLE VALIDATE;  -- Rwanda lies between about 1 and 3 degrees south; rejects swapped or mistyped coordinates.
ALTER TABLE water_points ADD CONSTRAINT ck_water_points_longitude CHECK (longitude BETWEEN 28.8 AND 31) ENABLE VALIDATE;  -- Rwanda lies between about 28.8 and 31 degrees east.
ALTER TABLE water_points ADD CONSTRAINT ck_water_points_elevation_m CHECK (elevation_m >= 0) ENABLE VALIDATE;  -- No water point is below sea level in Rwanda.
ALTER TABLE water_points ADD CONSTRAINT ck_water_points_current_status CHECK (current_status IN ('Functional','Needs maintenance','Unknown')) ENABLE VALIDATE;  -- Fixed list of statuses used by the process.
ALTER TABLE water_points ADD CONSTRAINT ck_water_points_is_active CHECK (is_active IN ('Y','N')) ENABLE VALIDATE;  -- Only Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_observation_date CHECK (observation_date >= DATE '2000-01-01') ENABLE VALIDATE;  -- Rejects impossible dates such as 1900-01-00 from a bad conversion.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_users_served CHECK (users_served >= 0) ENABLE VALIDATE;  -- A count of people cannot be negative.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_seconds_to_fill_20l CHECK (seconds_to_fill_20l > 0) ENABLE VALIDATE;  -- Filling a container takes time.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_liters_per_person_per_day CHECK (liters_per_person_per_day >= 0) ENABLE VALIDATE;  -- A volume cannot be negative.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_functional_over_3_months CHECK (functional_over_3_months IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_source_protected CHECK (source_protected IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_meets_users_standard CHECK (meets_users_standard IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_out_of_service_or_broken CHECK (out_of_service_or_broken IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_broken_once_per_month_or_less CHECK (broken_once_per_month_or_less IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_broken_one_day_or_less CHECK (broken_one_day_or_less IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_out_of_service_one_day_or_less_per_month CHECK (out_of_service_one_day_or_less_per_month IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_water_available_on_visit CHECK (water_available_on_visit IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_meets_quantity_standard CHECK (meets_quantity_standard IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_meets_quality_standard CHECK (meets_quality_standard IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE survey_observations ADD CONSTRAINT ck_survey_observations_good_overall_condition CHECK (good_overall_condition IN ('Y','N')) ENABLE VALIDATE;  -- Yes/no flag stored as Y or N.
ALTER TABLE water_quality_results ADD CONSTRAINT ck_water_quality_results_meets_standard CHECK (meets_standard IN ('Y','N')) ENABLE VALIDATE;  -- Only Y or N.
ALTER TABLE app_users ADD CONSTRAINT ck_app_users_role CHECK (role IN ('Coordinator','Inspector','Technician','Manager')) ENABLE VALIDATE;  -- The four roles of the process.
ALTER TABLE app_users ADD CONSTRAINT ck_app_users_is_active CHECK (is_active IN ('Y','N')) ENABLE VALIDATE;  -- Only Y or N.
ALTER TABLE technicians ADD CONSTRAINT ck_technicians_employer_type CHECK (employer_type IN ('District','Contracted')) ENABLE VALIDATE;  -- The two employer types in Phase I.
ALTER TABLE technicians ADD CONSTRAINT ck_technicians_is_active CHECK (is_active IN ('Y','N')) ENABLE VALIDATE;  -- Only Y or N.
ALTER TABLE fault_reports ADD CONSTRAINT ck_fault_reports_reporter_role CHECK (reporter_role IN ('Community representative','Caretaker')) ENABLE VALIDATE;  -- The reporting role modeled in Phase I.
ALTER TABLE fault_reports ADD CONSTRAINT ck_fault_reports_priority_class CHECK (priority_class IN ('Critical','High','Medium','Low')) ENABLE VALIDATE;  -- The four priority classes.
ALTER TABLE fault_reports ADD CONSTRAINT ck_fault_reports_status CHECK (status IN ('Open','Awaiting assignment','In progress','Closed')) ENABLE VALIDATE;  -- The report life cycle.
ALTER TABLE fault_reports ADD CONSTRAINT ck_fault_reports_closed_date CHECK (closed_date IS NULL OR closed_date >= reported_date) ENABLE VALIDATE;  -- A report cannot be closed before it was reported.
ALTER TABLE fault_reports ADD CONSTRAINT ck_fault_reports_status_closed_date CHECK ((status = 'Closed' AND closed_date IS NOT NULL) OR (status <> 'Closed' AND closed_date IS NULL)) ENABLE VALIDATE;  -- The closing date exists exactly when the report is Closed.
ALTER TABLE inspections ADD CONSTRAINT ck_inspections_inspection_type CHECK (inspection_type IN ('Routine','Fault','Verification')) ENABLE VALIDATE;  -- The three inspection types of the process.
ALTER TABLE inspections ADD CONSTRAINT ck_inspections_status CHECK (status IN ('Scheduled','Completed','Cancelled')) ENABLE VALIDATE;  -- The inspection life cycle.
ALTER TABLE inspections ADD CONSTRAINT ck_inspections_actual_date CHECK (status <> 'Completed' OR actual_date IS NOT NULL) ENABLE VALIDATE;  -- A completed inspection must say when it happened.
ALTER TABLE work_orders ADD CONSTRAINT ck_work_orders_status CHECK (status IN ('Open','Closed','Reopened')) ENABLE VALIDATE;  -- The work order life cycle.
ALTER TABLE work_orders ADD CONSTRAINT ck_work_orders_closed_date CHECK (closed_date IS NULL OR closed_date >= opened_date) ENABLE VALIDATE;  -- A work order cannot close before it opened (Phase I rule).
ALTER TABLE work_orders ADD CONSTRAINT ck_work_orders_status_closed_date CHECK ((status = 'Closed' AND closed_date IS NOT NULL) OR (status <> 'Closed' AND closed_date IS NULL)) ENABLE VALIDATE;  -- The closing date exists exactly when the work order is Closed; reopening clears it.
ALTER TABLE work_orders ADD CONSTRAINT ck_work_orders_reopen_reason CHECK (status <> 'Reopened' OR reopen_reason IS NOT NULL) ENABLE VALIDATE;  -- A reopened work order must explain why.
ALTER TABLE maintenance_records ADD CONSTRAINT ck_maintenance_records_reported_outcome CHECK (reported_outcome IN ('Repaired','Not repaired')) ENABLE VALIDATE;  -- The two outcomes a technician can report.
ALTER TABLE maintenance_records ADD CONSTRAINT ck_maintenance_records_verified_result CHECK (verified_result IN ('Working','Not working')) ENABLE VALIDATE;  -- The two results an inspector can find.
ALTER TABLE audit_log ADD CONSTRAINT ck_audit_log_action CHECK (action IN ('INSERT','UPDATE','DELETE')) ENABLE VALIDATE;  -- The three logged operations.

-- 4. Foreign keys with their delete rule (NO ACTION is Oracle's default, so no clause is written).
ALTER TABLE sectors ADD CONSTRAINT fk_sectors_districts FOREIGN KEY (district_id) REFERENCES districts (district_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE cells ADD CONSTRAINT fk_cells_sectors FOREIGN KEY (sector_id) REFERENCES sectors (sector_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE villages ADD CONSTRAINT fk_villages_cells FOREIGN KEY (cell_id) REFERENCES cells (cell_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE water_points ADD CONSTRAINT fk_water_points_villages FOREIGN KEY (village_id) REFERENCES villages (village_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE water_points ADD CONSTRAINT fk_water_points_technologies FOREIGN KEY (technology_id) REFERENCES technologies (technology_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE survey_observations ADD CONSTRAINT fk_survey_observations_water_points FOREIGN KEY (water_point_id) REFERENCES water_points (water_point_id) ON DELETE CASCADE ENABLE VALIDATE;  -- CASCADE
ALTER TABLE water_quality_results ADD CONSTRAINT fk_water_quality_results_survey_observations FOREIGN KEY (observation_id) REFERENCES survey_observations (observation_id) ON DELETE CASCADE ENABLE VALIDATE;  -- CASCADE
ALTER TABLE water_quality_results ADD CONSTRAINT fk_water_quality_results_water_quality_tests FOREIGN KEY (test_id) REFERENCES water_quality_tests (test_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE fault_reports ADD CONSTRAINT fk_fault_reports_water_points FOREIGN KEY (water_point_id) REFERENCES water_points (water_point_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE fault_reports ADD CONSTRAINT fk_fault_reports_app_users FOREIGN KEY (registered_by) REFERENCES app_users (user_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE inspections ADD CONSTRAINT fk_inspections_water_points FOREIGN KEY (water_point_id) REFERENCES water_points (water_point_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE inspections ADD CONSTRAINT fk_inspections_fault_reports FOREIGN KEY (fault_report_id) REFERENCES fault_reports (fault_report_id) ON DELETE SET NULL ENABLE VALIDATE;  -- SET NULL
ALTER TABLE inspections ADD CONSTRAINT fk_inspections_app_users FOREIGN KEY (inspector_id) REFERENCES app_users (user_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE work_orders ADD CONSTRAINT fk_work_orders_fault_reports FOREIGN KEY (fault_report_id) REFERENCES fault_reports (fault_report_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE work_orders ADD CONSTRAINT fk_work_orders_technicians FOREIGN KEY (technician_id) REFERENCES technicians (technician_id) ENABLE VALIDATE;  -- NO ACTION
ALTER TABLE maintenance_records ADD CONSTRAINT fk_maintenance_records_work_orders FOREIGN KEY (work_order_id) REFERENCES work_orders (work_order_id) ON DELETE CASCADE ENABLE VALIDATE;  -- CASCADE
ALTER TABLE maintenance_records ADD CONSTRAINT fk_maintenance_records_inspections FOREIGN KEY (verification_inspection_id) REFERENCES inspections (inspection_id) ON DELETE SET NULL ENABLE VALIDATE;  -- SET NULL
ALTER TABLE audit_log ADD CONSTRAINT fk_audit_log_app_users FOREIGN KEY (changed_by) REFERENCES app_users (user_id) ON DELETE SET NULL ENABLE VALIDATE;  -- SET NULL

-- 5. Proof: every constraint of the project tables, with its status.
COLUMN constraint_name FORMAT A62
COLUMN table_name FORMAT A24
COLUMN type FORMAT A12
SELECT constraint_name,
       DECODE(constraint_type,'P','PRIMARY KEY','U','UNIQUE','R','FOREIGN KEY','C','CHECK/NOT NULL',constraint_type) AS type,
       table_name, status, validated, delete_rule
  FROM user_constraints
 WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG')
 ORDER BY table_name, constraint_type, constraint_name;

-- Must return 0: no constraint disabled or not validated, and none with a system-generated name.
SELECT COUNT(*) AS not_enabled_validated_or_sys_named
  FROM user_constraints
 WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG')
   AND (status <> 'ENABLED' OR validated <> 'VALIDATED' OR constraint_name LIKE 'SYS\_C%' ESCAPE '\');
