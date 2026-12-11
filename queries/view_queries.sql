-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : view_queries.sql
-- Purpose     : Task 6 - query every view and show the results
-- Run as      : michel_admin, connected to the PDB wed_29055_michel_aquawatch_db (after 07_load_tables.sql)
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

COLUMN pdb_name FORMAT A34
COLUMN db_user  FORMAT A14
COLUMN run_time FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

COLUMN water_point_id FORMAT A28
PROMPT === vw_water_point_overview (reporting view) ===
SELECT water_point_id, district_name, village_name, technology_name, current_status, users_served, service_score, service_level
  FROM vw_water_point_overview ORDER BY water_point_id FETCH FIRST 10 ROWS ONLY;
PROMPT === vw_district_summary (summary view, GROUP BY) ===
SELECT * FROM vw_district_summary ORDER BY district_name;
PROMPT === vw_service_level_summary (summary view, GROUP BY on two columns) ===
SELECT * FROM vw_service_level_summary ORDER BY district_name, service_level;
PROMPT === vw_water_quality_summary (joins 8 tables) ===
SELECT * FROM vw_water_quality_summary ORDER BY district_name, test_name;
PROMPT === vw_water_points_map (WITH READ ONLY) ===
SELECT * FROM vw_water_points_map ORDER BY water_point_id FETCH FIRST 10 ROWS ONLY;
PROMPT === vw_open_fault_reports (WITH CHECK OPTION): empty until fault reports are registered in Phase V ===
SELECT * FROM vw_open_fault_reports;
PROMPT === The two protected views reject changes (details in database/tests/08_constraint_tests.sql, tests 12 and 13) ===
SELECT view_name, read_only FROM user_views WHERE view_name IN ('VW_WATER_POINTS_MAP','VW_OPEN_FAULT_REPORTS') ORDER BY view_name;
