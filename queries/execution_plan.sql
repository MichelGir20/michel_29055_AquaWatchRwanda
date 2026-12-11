-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : execution_plan.sql
-- Purpose     : Task 5 - the execution plan of one query before and after adding an index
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

-- The query looks up the water points of the village that has the most water points.
COLUMN v_id NEW_VALUE v_id NOPRINT
SELECT village_id AS v_id FROM water_points GROUP BY village_id ORDER BY COUNT(*) DESC, village_id FETCH FIRST 1 ROWS ONLY;
PROMPT Village used for the test: &v_id

PROMPT === BEFORE: the index on water_points.village_id is dropped ===
DROP INDEX idx_water_points_village_id;
BEGIN DBMS_STATS.GATHER_TABLE_STATS(USER, 'WATER_POINTS', cascade => TRUE); END;
/
EXPLAIN PLAN SET STATEMENT_ID = 'before' FOR
SELECT water_point_id, technology_id, current_status FROM water_points WHERE village_id = &v_id;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'before', 'BASIC +COST +ROWS'));

PROMPT === AFTER: the index is created again, in the index tablespace ===
CREATE INDEX idx_water_points_village_id ON water_points (village_id) TABLESPACE aquawatch_idx;
BEGIN DBMS_STATS.GATHER_TABLE_STATS(USER, 'WATER_POINTS', cascade => TRUE); END;
/
EXPLAIN PLAN SET STATEMENT_ID = 'after' FOR
SELECT water_point_id, technology_id, current_status FROM water_points WHERE village_id = &v_id;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'after', 'BASIC +COST +ROWS'));

-- Read the two plans: before = TABLE ACCESS FULL (all 2,061 rows are read); after = INDEX RANGE SCAN on idx_water_points_village_id.
