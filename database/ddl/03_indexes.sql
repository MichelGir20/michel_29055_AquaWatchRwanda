-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 03_indexes.sql
-- Purpose     : Task 5 - index every foreign key and the columns used in WHERE, JOIN and ORDER BY, in the index tablespace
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

-- Foreign keys already covered: an index whose FIRST column is the foreign key column protects the join and the delete check.
--   sectors.district_id is covered by uq_sectors_district_id_sector_name
--   cells.sector_id is covered by uq_cells_sector_id_cell_name
--   villages.cell_id is covered by uq_villages_cell_id_village_name
--   survey_observations.water_point_id is covered by uq_survey_observations_water_point_id_observation_date
--   water_quality_results.observation_id is covered by pk_water_quality_results

-- FK to VILLAGES: joins from location to water points and the delete check on VILLAGES.
CREATE INDEX idx_water_points_village_id ON water_points (village_id) TABLESPACE aquawatch_idx;

-- FK to TECHNOLOGIES: technology summaries and the delete check.
CREATE INDEX idx_water_points_technology_id ON water_points (technology_id) TABLESPACE aquawatch_idx;

-- WHERE: the coordinator lists water points that need maintenance.
CREATE INDEX idx_water_points_current_status ON water_points (current_status) TABLESPACE aquawatch_idx;

-- WHERE and ORDER BY: date-range reports and the latest visit per water point.
CREATE INDEX idx_survey_observations_observation_date ON survey_observations (observation_date) TABLESPACE aquawatch_idx;

-- FK to WATER_QUALITY_TESTS: results per test (the observation_id side is covered by the primary key).
CREATE INDEX idx_water_quality_results_test_id ON water_quality_results (test_id) TABLESPACE aquawatch_idx;

-- Composite, unique and function-based: case-insensitive village search, and it blocks spelling variants such as Gatete/gatete in one cell.
CREATE UNIQUE INDEX idx_villages_cell_id_upper_name ON villages (cell_id, UPPER(village_name)) TABLESPACE aquawatch_idx;

-- Composite and FK to WATER_POINTS: open reports per water point (the duplicate-report check in step G1).
CREATE INDEX idx_fault_reports_water_point_id_status ON fault_reports (water_point_id, status) TABLESPACE aquawatch_idx;

-- FK to APP_USERS: reports per user and the delete check.
CREATE INDEX idx_fault_reports_registered_by ON fault_reports (registered_by) TABLESPACE aquawatch_idx;

-- FK to WATER_POINTS: inspection history of a water point.
CREATE INDEX idx_inspections_water_point_id ON inspections (water_point_id) TABLESPACE aquawatch_idx;

-- FK to FAULT_REPORTS: inspections of a report; makes ON DELETE SET NULL fast.
CREATE INDEX idx_inspections_fault_report_id ON inspections (fault_report_id) TABLESPACE aquawatch_idx;

-- FK to APP_USERS: an inspector's schedule.
CREATE INDEX idx_inspections_inspector_id ON inspections (inspector_id) TABLESPACE aquawatch_idx;

-- Composite, WHERE and ORDER BY: scheduled and overdue inspection lists.
CREATE INDEX idx_inspections_status_planned_date ON inspections (status, planned_date) TABLESPACE aquawatch_idx;

-- FK to FAULT_REPORTS: the work orders of a report.
CREATE INDEX idx_work_orders_fault_report_id ON work_orders (fault_report_id) TABLESPACE aquawatch_idx;

-- FK to TECHNICIANS: a technician's workload.
CREATE INDEX idx_work_orders_technician_id ON work_orders (technician_id) TABLESPACE aquawatch_idx;

-- FK to WORK_ORDERS: attempts per work order; makes ON DELETE CASCADE fast.
CREATE INDEX idx_maintenance_records_work_order_id ON maintenance_records (work_order_id) TABLESPACE aquawatch_idx;

-- FK to INSPECTIONS: finds the attempt a verification belongs to; makes ON DELETE SET NULL fast.
CREATE INDEX idx_maintenance_records_verification_inspection_id ON maintenance_records (verification_inspection_id) TABLESPACE aquawatch_idx;

-- FK to APP_USERS: audit trail per user.
CREATE INDEX idx_audit_log_changed_by ON audit_log (changed_by) TABLESPACE aquawatch_idx;

-- Proof 1: all indexes and where they are stored (constraint indexes included). Every row must show AQUAWATCH_IDX.
COLUMN index_name FORMAT A62
COLUMN table_name FORMAT A24
SELECT index_name, table_name, uniqueness, tablespace_name FROM user_indexes
 WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG') ORDER BY table_name, index_name;

-- Proof 2: foreign keys whose first column has no index. Must return no rows.
SELECT c.table_name, cc.column_name, c.constraint_name
  FROM user_constraints c
  JOIN user_cons_columns cc ON cc.constraint_name = c.constraint_name AND cc.position = 1
 WHERE c.constraint_type = 'R'
   AND NOT EXISTS (SELECT 1 FROM user_ind_columns ic
                    WHERE ic.table_name = c.table_name AND ic.column_name = cc.column_name AND ic.column_position = 1);
