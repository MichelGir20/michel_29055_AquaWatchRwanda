-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 10_validation.sql
-- Purpose     : Task 10 - compare row counts, look for orphans, confirm all constraints are ENABLED VALIDATED and test the calculated values
-- Run as      : michel_admin, connected to the PDB wed_29055_michel_aquawatch_db
-- Course      : INSY 8311 Database Development with PL/SQL, Phase IV
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 220
SET PAGESIZE 200
WHENEVER SQLERROR CONTINUE

-- Safety check: this script must run as MICHEL_ADMIN inside the project PDB, not in the CDB root.
BEGIN
  IF NOT REGEXP_LIKE(SYS_CONTEXT('USERENV','CON_NAME'), '_29055_michel_aquawatch_db$', 'i')
     OR SYS_CONTEXT('USERENV','SESSION_USER') <> 'MICHEL_ADMIN' THEN
    RAISE_APPLICATION_ERROR(-20100, 'Connect as michel_admin to the PDB wed_29055_michel_aquawatch_db first.');
  END IF;
END;
/

-- Every check below has an expected value; the summary at the end must show PASS on every line.
COLUMN pdb_name FORMAT A34
COLUMN db_user  FORMAT A14
COLUMN run_time FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT
PROMPT === 1. Row counts: staging against the real tables, with the reason for each difference ===
COLUMN object_name FORMAT A24
COLUMN note FORMAT A86
SELECT 'stg_wfp_raw' AS object_name, COUNT(*) AS row_count, 2062 AS expected,
       'The raw file as text, including 1 placeholder row without an Instance Id' AS note FROM stg_wfp_raw
UNION ALL SELECT 'stg_wfp_clean', COUNT(*), 2061, 'Raw rows minus the placeholder row removed in cleaning step 1; no duplicates were found' FROM stg_wfp_clean
UNION ALL SELECT 'districts', COUNT(*), (SELECT COUNT(DISTINCT geo_level_2) FROM stg_wfp_clean), 'Distinct districts in the cleaned staging table' FROM districts
UNION ALL SELECT 'sectors', COUNT(*), (SELECT COUNT(*) FROM (SELECT DISTINCT geo_level_2, geo_level_3 FROM stg_wfp_clean)), 'Distinct district and sector pairs' FROM sectors
UNION ALL SELECT 'cells', COUNT(*), (SELECT COUNT(*) FROM (SELECT DISTINCT geo_level_2, geo_level_3, geo_level_4 FROM stg_wfp_clean)), 'Distinct paths to a cell (cell names alone repeat)' FROM cells
UNION ALL SELECT 'villages', COUNT(*), (SELECT COUNT(*) FROM (SELECT DISTINCT geo_level_2, geo_level_3, geo_level_4, geo_level_5 FROM stg_wfp_clean)), 'Distinct paths to a village (village names alone repeat)' FROM villages
UNION ALL SELECT 'technologies', COUNT(*), 8, '9 technology and improved pairs in the raw file; cleaning step 6 removes the unimproved Other of one conflicting row' FROM technologies
UNION ALL SELECT 'water_points', COUNT(*), (SELECT COUNT(*) FROM stg_wfp_clean), 'One water point per cleaned staging row' FROM water_points
UNION ALL SELECT 'survey_observations', COUNT(*), (SELECT COUNT(*) FROM stg_wfp_clean), 'One survey visit per cleaned staging row' FROM survey_observations
UNION ALL SELECT 'water_quality_tests', COUNT(*), 4, 'The four test columns became four test rows' FROM water_quality_tests
UNION ALL SELECT 'water_quality_results', COUNT(*), 6720, '1,680 visits with results x 4 tests; 381 visits have no test results, so they have no rows' FROM water_quality_results;

PROMPT
PROMPT === 2. Orphan check: child rows whose parent is missing (every line must be 0) ===
COLUMN foreign_key FORMAT A58
SELECT 'fk_sectors_districts' AS foreign_key, COUNT(*) AS orphan_rows FROM sectors c WHERE c.district_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM districts p WHERE p.district_id = c.district_id)
UNION ALL SELECT 'fk_cells_sectors' AS foreign_key, COUNT(*) AS orphan_rows FROM cells c WHERE c.sector_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sectors p WHERE p.sector_id = c.sector_id)
UNION ALL SELECT 'fk_villages_cells' AS foreign_key, COUNT(*) AS orphan_rows FROM villages c WHERE c.cell_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cells p WHERE p.cell_id = c.cell_id)
UNION ALL SELECT 'fk_water_points_villages' AS foreign_key, COUNT(*) AS orphan_rows FROM water_points c WHERE c.village_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM villages p WHERE p.village_id = c.village_id)
UNION ALL SELECT 'fk_water_points_technologies' AS foreign_key, COUNT(*) AS orphan_rows FROM water_points c WHERE c.technology_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM technologies p WHERE p.technology_id = c.technology_id)
UNION ALL SELECT 'fk_survey_observations_water_points' AS foreign_key, COUNT(*) AS orphan_rows FROM survey_observations c WHERE c.water_point_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM water_points p WHERE p.water_point_id = c.water_point_id)
UNION ALL SELECT 'fk_water_quality_results_survey_observations' AS foreign_key, COUNT(*) AS orphan_rows FROM water_quality_results c WHERE c.observation_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM survey_observations p WHERE p.observation_id = c.observation_id)
UNION ALL SELECT 'fk_water_quality_results_water_quality_tests' AS foreign_key, COUNT(*) AS orphan_rows FROM water_quality_results c WHERE c.test_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM water_quality_tests p WHERE p.test_id = c.test_id)
UNION ALL SELECT 'fk_fault_reports_water_points' AS foreign_key, COUNT(*) AS orphan_rows FROM fault_reports c WHERE c.water_point_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM water_points p WHERE p.water_point_id = c.water_point_id)
UNION ALL SELECT 'fk_fault_reports_app_users' AS foreign_key, COUNT(*) AS orphan_rows FROM fault_reports c WHERE c.registered_by IS NOT NULL AND NOT EXISTS (SELECT 1 FROM app_users p WHERE p.user_id = c.registered_by)
UNION ALL SELECT 'fk_inspections_water_points' AS foreign_key, COUNT(*) AS orphan_rows FROM inspections c WHERE c.water_point_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM water_points p WHERE p.water_point_id = c.water_point_id)
UNION ALL SELECT 'fk_inspections_fault_reports' AS foreign_key, COUNT(*) AS orphan_rows FROM inspections c WHERE c.fault_report_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM fault_reports p WHERE p.fault_report_id = c.fault_report_id)
UNION ALL SELECT 'fk_inspections_app_users' AS foreign_key, COUNT(*) AS orphan_rows FROM inspections c WHERE c.inspector_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM app_users p WHERE p.user_id = c.inspector_id)
UNION ALL SELECT 'fk_work_orders_fault_reports' AS foreign_key, COUNT(*) AS orphan_rows FROM work_orders c WHERE c.fault_report_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM fault_reports p WHERE p.fault_report_id = c.fault_report_id)
UNION ALL SELECT 'fk_work_orders_technicians' AS foreign_key, COUNT(*) AS orphan_rows FROM work_orders c WHERE c.technician_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM technicians p WHERE p.technician_id = c.technician_id)
UNION ALL SELECT 'fk_maintenance_records_work_orders' AS foreign_key, COUNT(*) AS orphan_rows FROM maintenance_records c WHERE c.work_order_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM work_orders p WHERE p.work_order_id = c.work_order_id)
UNION ALL SELECT 'fk_maintenance_records_inspections' AS foreign_key, COUNT(*) AS orphan_rows FROM maintenance_records c WHERE c.verification_inspection_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM inspections p WHERE p.inspection_id = c.verification_inspection_id)
UNION ALL SELECT 'fk_audit_log_app_users' AS foreign_key, COUNT(*) AS orphan_rows FROM audit_log c WHERE c.changed_by IS NOT NULL AND NOT EXISTS (SELECT 1 FROM app_users p WHERE p.user_id = c.changed_by);

PROMPT
PROMPT === 3. Constraints: how many are enabled and validated (the last line must show 0 problems) ===
SELECT constraint_type, status, validated, COUNT(*) AS constraints FROM user_constraints
 WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG') GROUP BY constraint_type, status, validated ORDER BY constraint_type;
SELECT COUNT(*) AS constraints_not_enabled_or_not_validated FROM user_constraints
 WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG') AND (status <> 'ENABLED' OR validated <> 'VALIDATED');

PROMPT
PROMPT === 4. The calculated service score and level against the values in the source file ===
SELECT COUNT(*) AS rows_checked,
       SUM(CASE WHEN o.service_score = s.score_n THEN 1 ELSE 0 END) AS score_matches_source,
       SUM(CASE WHEN s.level_of_service LIKE o.service_level || '%' THEN 1 ELSE 0 END) AS level_matches_source
  FROM vw_water_point_overview o JOIN stg_wfp_clean s ON s.unique_id = o.water_point_id;

PROMPT
PROMPT === 5. Data checks: status, supply type and water points per district ===
SELECT current_status, COUNT(*) AS water_points FROM water_points GROUP BY current_status ORDER BY current_status;
SELECT NVL(supply_type, '(none)') AS supply_type, COUNT(*) AS water_points FROM water_points GROUP BY supply_type ORDER BY supply_type;
SELECT district_name, water_points, improved_pct, people_served FROM vw_district_summary ORDER BY district_name;

PROMPT
PROMPT === 6. Joins, GROUP BY and subqueries (more in queries/test_queries.sql) ===
SELECT d.district_name, COUNT(*) AS water_points
  FROM water_points wp JOIN villages v ON v.village_id = wp.village_id JOIN cells c ON c.cell_id = v.cell_id
  JOIN sectors s ON s.sector_id = c.sector_id JOIN districts d ON d.district_id = s.district_id
 GROUP BY d.district_name ORDER BY d.district_name;
SELECT COUNT(*) AS water_points_above_average_users FROM survey_observations WHERE users_served > (SELECT AVG(users_served) FROM survey_observations);
SELECT COUNT(*) AS water_points_without_test_results FROM water_points wp
 WHERE NOT EXISTS (SELECT 1 FROM survey_observations o JOIN water_quality_results r ON r.observation_id = o.observation_id WHERE o.water_point_id = wp.water_point_id);

PROMPT
PROMPT === 7. SUMMARY: every line must say PASS ===
COLUMN check_name FORMAT A62
WITH orphans AS (
  SELECT COUNT(*) AS n FROM sectors c WHERE c.district_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM districts p WHERE p.district_id = c.district_id)
UNION ALL   SELECT COUNT(*) AS n FROM cells c WHERE c.sector_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sectors p WHERE p.sector_id = c.sector_id)
UNION ALL   SELECT COUNT(*) AS n FROM villages c WHERE c.cell_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cells p WHERE p.cell_id = c.cell_id)
UNION ALL   SELECT COUNT(*) AS n FROM water_points c WHERE c.village_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM villages p WHERE p.village_id = c.village_id)
UNION ALL   SELECT COUNT(*) AS n FROM water_points c WHERE c.technology_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM technologies p WHERE p.technology_id = c.technology_id)
UNION ALL   SELECT COUNT(*) AS n FROM survey_observations c WHERE c.water_point_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM water_points p WHERE p.water_point_id = c.water_point_id)
UNION ALL   SELECT COUNT(*) AS n FROM water_quality_results c WHERE c.observation_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM survey_observations p WHERE p.observation_id = c.observation_id)
UNION ALL   SELECT COUNT(*) AS n FROM water_quality_results c WHERE c.test_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM water_quality_tests p WHERE p.test_id = c.test_id)
UNION ALL   SELECT COUNT(*) AS n FROM fault_reports c WHERE c.water_point_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM water_points p WHERE p.water_point_id = c.water_point_id)
UNION ALL   SELECT COUNT(*) AS n FROM fault_reports c WHERE c.registered_by IS NOT NULL AND NOT EXISTS (SELECT 1 FROM app_users p WHERE p.user_id = c.registered_by)
UNION ALL   SELECT COUNT(*) AS n FROM inspections c WHERE c.water_point_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM water_points p WHERE p.water_point_id = c.water_point_id)
UNION ALL   SELECT COUNT(*) AS n FROM inspections c WHERE c.fault_report_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM fault_reports p WHERE p.fault_report_id = c.fault_report_id)
UNION ALL   SELECT COUNT(*) AS n FROM inspections c WHERE c.inspector_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM app_users p WHERE p.user_id = c.inspector_id)
UNION ALL   SELECT COUNT(*) AS n FROM work_orders c WHERE c.fault_report_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM fault_reports p WHERE p.fault_report_id = c.fault_report_id)
UNION ALL   SELECT COUNT(*) AS n FROM work_orders c WHERE c.technician_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM technicians p WHERE p.technician_id = c.technician_id)
UNION ALL   SELECT COUNT(*) AS n FROM maintenance_records c WHERE c.work_order_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM work_orders p WHERE p.work_order_id = c.work_order_id)
UNION ALL   SELECT COUNT(*) AS n FROM maintenance_records c WHERE c.verification_inspection_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM inspections p WHERE p.inspection_id = c.verification_inspection_id)
UNION ALL   SELECT COUNT(*) AS n FROM audit_log c WHERE c.changed_by IS NOT NULL AND NOT EXISTS (SELECT 1 FROM app_users p WHERE p.user_id = c.changed_by)
), checks AS (
  SELECT 'Raw staging rows' AS check_name, (SELECT COUNT(*) FROM stg_wfp_raw) AS actual, 2062 AS expected FROM dual
  UNION ALL SELECT 'Clean staging rows', (SELECT COUNT(*) FROM stg_wfp_clean), 2061 FROM dual
  UNION ALL SELECT 'Water points loaded', (SELECT COUNT(*) FROM water_points), (SELECT COUNT(*) FROM stg_wfp_clean) FROM dual
  UNION ALL SELECT 'Survey observations loaded', (SELECT COUNT(*) FROM survey_observations), (SELECT COUNT(*) FROM stg_wfp_clean) FROM dual
  UNION ALL SELECT 'Water quality results loaded', (SELECT COUNT(*) FROM water_quality_results), 6720 FROM dual
  UNION ALL SELECT 'Orphan rows in all 18 foreign keys', (SELECT SUM(n) FROM orphans), 0 FROM dual
  UNION ALL SELECT 'Constraints not enabled or not validated', (SELECT COUNT(*) FROM user_constraints WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG') AND (status <> 'ENABLED' OR validated <> 'VALIDATED')), 0 FROM dual
  UNION ALL SELECT 'Constraints with a system-generated name', (SELECT COUNT(*) FROM user_constraints WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG') AND constraint_name LIKE 'SYS\_C%' ESCAPE '\'), 0 FROM dual
  UNION ALL SELECT 'Calculated service score equals the source score', (SELECT COUNT(*) FROM vw_water_point_overview o JOIN stg_wfp_clean s ON s.unique_id = o.water_point_id WHERE o.service_score = s.score_n), 2061 FROM dual
  UNION ALL SELECT 'Calculated service level equals the source level', (SELECT COUNT(*) FROM vw_water_point_overview o JOIN stg_wfp_clean s ON s.unique_id = o.water_point_id WHERE s.level_of_service LIKE o.service_level || '%'), 2061 FROM dual
  UNION ALL SELECT 'Indexes outside aquawatch_idx', (SELECT COUNT(*) FROM user_indexes WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG') AND tablespace_name <> 'AQUAWATCH_IDX'), 0 FROM dual
)
SELECT check_name, actual, expected, CASE WHEN actual = expected THEN 'PASS' ELSE 'FAIL' END AS result FROM checks;
