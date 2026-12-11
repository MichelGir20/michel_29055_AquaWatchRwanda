-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 08_constraint_tests.sql
-- Purpose     : Task 3 - prove the constraints work: one rejected insert or update for each constraint type, with the Oracle error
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

-- Every test runs inside a PL/SQL block that catches the error and prints it, then rolls back, so no test data is kept.
COLUMN pdb_name FORMAT A34
COLUMN db_user  FORMAT A14
COLUMN run_time FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT
PROMPT === TEST 1: PRIMARY KEY pk_water_points: a second water point with an existing id ===
DECLARE
BEGIN
  INSERT INTO water_points (water_point_id, village_id, technology_id, latitude, longitude)
  SELECT water_point_id, village_id, technology_id, latitude, longitude FROM water_points WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 2: FOREIGN KEY fk_sectors_districts: a sector whose district does not exist ===
DECLARE
BEGIN
  INSERT INTO sectors (district_id, sector_name) VALUES (999999, 'Test sector');
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 3: NOT NULL nn_districts_district_name: a district without a name ===
DECLARE
BEGIN
  INSERT INTO districts (district_name) VALUES (NULL);
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 4: UNIQUE uq_districts_district_name: a second district with an existing name ===
DECLARE
BEGIN
  INSERT INTO districts (district_name) SELECT district_name FROM districts WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 5: UNIQUE (two columns) uq_survey_observations_water_point_id_observation_date: the same visit twice ===
DECLARE
BEGIN
  INSERT INTO survey_observations (water_point_id, observation_date, users_served)
  SELECT water_point_id, observation_date, users_served FROM survey_observations WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 6: CHECK ck_water_points_latitude: a latitude outside Rwanda (10 degrees) ===
DECLARE
BEGIN
  INSERT INTO water_points (water_point_id, village_id, technology_id, latitude, longitude)
  VALUES ('TEST-LAT', (SELECT MIN(village_id) FROM villages), (SELECT MIN(technology_id) FROM technologies), 10, 30);
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 7: CHECK ck_survey_observations_users_served: an UPDATE to a negative number of users ===
DECLARE
BEGIN
  UPDATE survey_observations SET users_served = -5
   WHERE observation_id = (SELECT MIN(observation_id) FROM survey_observations);
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 8: CHECK ck_districts_district_name: a name with a leading space (the data problem found in the raw file) ===
DECLARE
BEGIN
  INSERT INTO districts (district_name) VALUES (' Test district');
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 9: CHECK ck_fault_reports_status: a status that is not in the list ===
DECLARE
BEGIN
  INSERT INTO fault_reports (water_point_id, registered_by, description, reporter_role, status)
  VALUES ((SELECT MIN(water_point_id) FROM water_points), (SELECT MIN(user_id) FROM app_users), 'TEST', 'Caretaker', 'Archived');
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 10: CHECK ck_work_orders_closed_date: a work order closed before it was opened (Phase I rule) ===
DECLARE
  v_fr NUMBER;
BEGIN
  INSERT INTO fault_reports (water_point_id, registered_by, description, reporter_role)
  VALUES ((SELECT MIN(water_point_id) FROM water_points), (SELECT MIN(user_id) FROM app_users), 'TEST', 'Caretaker')
  RETURNING fault_report_id INTO v_fr;
  INSERT INTO work_orders (fault_report_id, technician_id, opened_date, closed_date, status)
  VALUES (v_fr, (SELECT MIN(technician_id) FROM technicians), SYSDATE, SYSDATE - 5, 'Closed');
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 11: DEFAULT: an insert that leaves out is_active and current_status is ACCEPTED and gets the defaults ===
DECLARE
  v_active VARCHAR2(1);
  v_status VARCHAR2(20);
BEGIN
  INSERT INTO water_points (water_point_id, village_id, technology_id, latitude, longitude)
  VALUES ('TEST-DEFAULT', (SELECT MIN(village_id) FROM villages), (SELECT MIN(technology_id) FROM technologies), -1.9, 30.0);
  SELECT is_active, current_status INTO v_active, v_status FROM water_points WHERE water_point_id = 'TEST-DEFAULT';
  DBMS_OUTPUT.PUT_LINE('ACCEPTED. Defaults applied: is_active = ' || v_active || ', current_status = ' || v_status);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 12: WITH READ ONLY vw_water_points_map: an UPDATE through the view ===
DECLARE
BEGIN
  UPDATE vw_water_points_map SET current_status = 'Functional' WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === TEST 13: WITH CHECK OPTION vw_open_fault_reports: an UPDATE that would move the row out of the view (closing it) ===
DECLARE
  v_fr NUMBER;
BEGIN
  INSERT INTO fault_reports (water_point_id, registered_by, description, reporter_role)
  VALUES ((SELECT MIN(water_point_id) FROM water_points), (SELECT MIN(user_id) FROM app_users), 'TEST', 'Caretaker')
  RETURNING fault_report_id INTO v_fr;
  UPDATE vw_open_fault_reports SET status = 'Closed', closed_date = SYSDATE WHERE fault_report_id = v_fr;
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - the constraint did not work');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('REJECTED as expected: ' || SQLERRM);
END;
/
ROLLBACK;

PROMPT
PROMPT === Status of all constraints of the project tables ===
COLUMN pdb_name FORMAT A34
COLUMN db_user  FORMAT A14
COLUMN run_time FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

COLUMN constraint_name FORMAT A62
COLUMN table_name FORMAT A24
SELECT constraint_name,
       DECODE(constraint_type,'P','PRIMARY KEY','U','UNIQUE','R','FOREIGN KEY','C','CHECK/NOT NULL',constraint_type) AS type,
       table_name, status, validated
  FROM user_constraints
 WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG')
 ORDER BY table_name, constraint_type, constraint_name;
SELECT constraint_type, status, validated, COUNT(*) AS constraints
  FROM user_constraints
 WHERE table_name IN ('DISTRICTS','SECTORS','CELLS','VILLAGES','TECHNOLOGIES','WATER_POINTS','SURVEY_OBSERVATIONS','WATER_QUALITY_TESTS','WATER_QUALITY_RESULTS','APP_USERS','TECHNICIANS','FAULT_REPORTS','INSPECTIONS','WORK_ORDERS','MAINTENANCE_RECORDS','AUDIT_LOG')
 GROUP BY constraint_type, status, validated ORDER BY constraint_type;
