-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 09_cascade_tests.sql
-- Purpose     : Task 4 - demonstrate ON DELETE CASCADE, ON DELETE SET NULL and NO ACTION; every demo is rolled back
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

COLUMN pdb_name FORMAT A34
COLUMN db_user  FORMAT A14
COLUMN run_time FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT
PROMPT === NO ACTION 1 (fk_sectors_districts): delete a district that still has sectors ===
DECLARE
  v_wp   VARCHAR2(40);
  v_user NUMBER;
  v_tech NUMBER;
  v_fr   NUMBER;
  v_wo   NUMBER;
  v_ins  NUMBER;
  n      NUMBER;
  m      NUMBER;
BEGIN
  SELECT MIN(water_point_id) INTO v_wp FROM water_points;
  SELECT user_id INTO v_user FROM app_users WHERE username = 'coordinator1';
  SELECT MIN(technician_id) INTO v_tech FROM technicians;
  SELECT COUNT(*) INTO n FROM sectors WHERE district_id = (SELECT district_id FROM districts WHERE district_name = 'Gicumbi');
  DBMS_OUTPUT.PUT_LINE('Before: Gicumbi has ' || n || ' sectors.');
  DELETE FROM districts WHERE district_name = 'Gicumbi';
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - problem');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Oracle answered: ' || SQLERRM);
    ROLLBACK;
END;
/

PROMPT
PROMPT === NO ACTION 2 (fk_fault_reports_water_points): delete a water point that has a fault report ===
DECLARE
  v_wp   VARCHAR2(40);
  v_user NUMBER;
  v_tech NUMBER;
  v_fr   NUMBER;
  v_wo   NUMBER;
  v_ins  NUMBER;
  n      NUMBER;
  m      NUMBER;
BEGIN
  SELECT MIN(water_point_id) INTO v_wp FROM water_points;
  SELECT user_id INTO v_user FROM app_users WHERE username = 'coordinator1';
  SELECT MIN(technician_id) INTO v_tech FROM technicians;
  INSERT INTO fault_reports (water_point_id, registered_by, description, reporter_role) VALUES (v_wp, v_user, 'TEST', 'Caretaker') RETURNING fault_report_id INTO v_fr;
  DBMS_OUTPUT.PUT_LINE('A fault report exists for water point ' || v_wp);
  DELETE FROM water_points WHERE water_point_id = v_wp;
  DBMS_OUTPUT.PUT_LINE('NOT REJECTED - problem');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Oracle answered: ' || SQLERRM);
    ROLLBACK;
END;
/

PROMPT
PROMPT === CASCADE 1 (fk_survey_observations_water_points, then fk_water_quality_results_survey_observations): delete a water point that has visits and test results ===
DECLARE
  v_wp   VARCHAR2(40);
  v_user NUMBER;
  v_tech NUMBER;
  v_fr   NUMBER;
  v_wo   NUMBER;
  v_ins  NUMBER;
  n      NUMBER;
  m      NUMBER;
BEGIN
  SELECT MIN(water_point_id) INTO v_wp FROM water_points;
  SELECT user_id INTO v_user FROM app_users WHERE username = 'coordinator1';
  SELECT MIN(technician_id) INTO v_tech FROM technicians;
  SELECT MIN(o.water_point_id) INTO v_wp FROM survey_observations o
   WHERE EXISTS (SELECT 1 FROM water_quality_results r WHERE r.observation_id = o.observation_id);
  SELECT COUNT(*) INTO n FROM survey_observations WHERE water_point_id = v_wp;
  SELECT COUNT(*) INTO m FROM water_quality_results r JOIN survey_observations o ON o.observation_id = r.observation_id WHERE o.water_point_id = v_wp;
  DBMS_OUTPUT.PUT_LINE('Before delete of water point ' || v_wp || ': ' || n || ' survey visit(s), ' || m || ' test result(s).');
  DELETE FROM water_points WHERE water_point_id = v_wp;
  SELECT COUNT(*) INTO n FROM survey_observations WHERE water_point_id = v_wp;
  SELECT COUNT(*) INTO m FROM water_quality_results r WHERE NOT EXISTS (SELECT 1 FROM survey_observations o WHERE o.observation_id = r.observation_id);
  DBMS_OUTPUT.PUT_LINE('After delete: ' || n || ' survey visit(s) left for it; ' || m || ' orphan test results. The children were deleted with the parent.');
  ROLLBACK;
  SELECT COUNT(*) INTO n FROM survey_observations WHERE water_point_id = v_wp;
  DBMS_OUTPUT.PUT_LINE('After ROLLBACK the demo is undone: ' || n || ' survey visit(s) are back.');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Oracle answered: ' || SQLERRM);
    ROLLBACK;
END;
/

PROMPT
PROMPT === CASCADE 2 (fk_maintenance_records_work_orders): delete a work order that has repair attempts ===
DECLARE
  v_wp   VARCHAR2(40);
  v_user NUMBER;
  v_tech NUMBER;
  v_fr   NUMBER;
  v_wo   NUMBER;
  v_ins  NUMBER;
  n      NUMBER;
  m      NUMBER;
BEGIN
  SELECT MIN(water_point_id) INTO v_wp FROM water_points;
  SELECT user_id INTO v_user FROM app_users WHERE username = 'coordinator1';
  SELECT MIN(technician_id) INTO v_tech FROM technicians;
  INSERT INTO fault_reports (water_point_id, registered_by, description, reporter_role) VALUES (v_wp, v_user, 'TEST', 'Caretaker') RETURNING fault_report_id INTO v_fr;
  INSERT INTO work_orders (fault_report_id, technician_id) VALUES (v_fr, v_tech) RETURNING work_order_id INTO v_wo;
  INSERT INTO maintenance_records (work_order_id, work_performed, reported_outcome) VALUES (v_wo, 'TEST attempt 1', 'Not repaired');
  INSERT INTO maintenance_records (work_order_id, work_performed, reported_outcome) VALUES (v_wo, 'TEST attempt 2', 'Repaired');
  SELECT COUNT(*) INTO n FROM maintenance_records WHERE work_order_id = v_wo;
  DBMS_OUTPUT.PUT_LINE('Before: work order ' || v_wo || ' has ' || n || ' repair attempts.');
  DELETE FROM work_orders WHERE work_order_id = v_wo;
  SELECT COUNT(*) INTO n FROM maintenance_records WHERE work_order_id = v_wo;
  DBMS_OUTPUT.PUT_LINE('After deleting the work order: ' || n || ' repair attempts left. They were deleted with it.');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Oracle answered: ' || SQLERRM);
    ROLLBACK;
END;
/

PROMPT
PROMPT === SET NULL 1 (fk_inspections_fault_reports): delete a fault report that has an inspection ===
DECLARE
  v_wp   VARCHAR2(40);
  v_user NUMBER;
  v_tech NUMBER;
  v_fr   NUMBER;
  v_wo   NUMBER;
  v_ins  NUMBER;
  n      NUMBER;
  m      NUMBER;
BEGIN
  SELECT MIN(water_point_id) INTO v_wp FROM water_points;
  SELECT user_id INTO v_user FROM app_users WHERE username = 'coordinator1';
  SELECT MIN(technician_id) INTO v_tech FROM technicians;
  INSERT INTO fault_reports (water_point_id, registered_by, description, reporter_role) VALUES (v_wp, v_user, 'TEST', 'Caretaker') RETURNING fault_report_id INTO v_fr;
  INSERT INTO inspections (water_point_id, fault_report_id, inspector_id, inspection_type, planned_date)
  VALUES (v_wp, v_fr, (SELECT user_id FROM app_users WHERE username = 'inspector1'), 'Fault', SYSDATE) RETURNING inspection_id INTO v_ins;
  SELECT fault_report_id INTO n FROM inspections WHERE inspection_id = v_ins;
  DBMS_OUTPUT.PUT_LINE('Before: inspection ' || v_ins || ' points to fault report ' || n);
  DELETE FROM fault_reports WHERE fault_report_id = v_fr;
  SELECT COUNT(*) INTO n FROM inspections WHERE inspection_id = v_ins;
  SELECT COUNT(*) INTO m FROM inspections WHERE inspection_id = v_ins AND fault_report_id IS NULL;
  DBMS_OUTPUT.PUT_LINE('After deleting the report: the inspection still exists (' || n || ') and its fault_report_id is NULL (' || m || ').');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Oracle answered: ' || SQLERRM);
    ROLLBACK;
END;
/

PROMPT
PROMPT === SET NULL 2 (fk_maintenance_records_inspections): delete the inspection that verified a repair attempt ===
DECLARE
  v_wp   VARCHAR2(40);
  v_user NUMBER;
  v_tech NUMBER;
  v_fr   NUMBER;
  v_wo   NUMBER;
  v_ins  NUMBER;
  n      NUMBER;
  m      NUMBER;
BEGIN
  SELECT MIN(water_point_id) INTO v_wp FROM water_points;
  SELECT user_id INTO v_user FROM app_users WHERE username = 'coordinator1';
  SELECT MIN(technician_id) INTO v_tech FROM technicians;
  INSERT INTO fault_reports (water_point_id, registered_by, description, reporter_role) VALUES (v_wp, v_user, 'TEST', 'Caretaker') RETURNING fault_report_id INTO v_fr;
  INSERT INTO inspections (water_point_id, fault_report_id, inspector_id, inspection_type, planned_date)
  VALUES (v_wp, v_fr, (SELECT user_id FROM app_users WHERE username = 'inspector1'), 'Verification', SYSDATE) RETURNING inspection_id INTO v_ins;
  INSERT INTO work_orders (fault_report_id, technician_id) VALUES (v_fr, v_tech) RETURNING work_order_id INTO v_wo;
  INSERT INTO maintenance_records (work_order_id, verification_inspection_id, work_performed, reported_outcome)
  VALUES (v_wo, v_ins, 'TEST attempt', 'Repaired');
  DBMS_OUTPUT.PUT_LINE('Before: the repair attempt is verified by inspection ' || v_ins);
  DELETE FROM inspections WHERE inspection_id = v_ins;
  SELECT COUNT(*) INTO n FROM maintenance_records WHERE work_order_id = v_wo;
  SELECT COUNT(*) INTO m FROM maintenance_records WHERE work_order_id = v_wo AND verification_inspection_id IS NULL;
  DBMS_OUTPUT.PUT_LINE('After deleting the inspection: the repair attempt still exists (' || n || ') and is now unverified (' || m || ').');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Oracle answered: ' || SQLERRM);
    ROLLBACK;
END;
/

PROMPT
PROMPT === SET NULL 3 (fk_audit_log_app_users): delete a user who has audit entries ===
DECLARE
  v_wp   VARCHAR2(40);
  v_user NUMBER;
  v_tech NUMBER;
  v_fr   NUMBER;
  v_wo   NUMBER;
  v_ins  NUMBER;
  n      NUMBER;
  m      NUMBER;
BEGIN
  SELECT MIN(water_point_id) INTO v_wp FROM water_points;
  SELECT user_id INTO v_user FROM app_users WHERE username = 'coordinator1';
  SELECT MIN(technician_id) INTO v_tech FROM technicians;
  INSERT INTO app_users (username, full_name, role) VALUES ('temp_user', 'Temporary User', 'Inspector') RETURNING user_id INTO v_user;
  INSERT INTO audit_log (changed_by, table_name, record_key, action) VALUES (v_user, 'WATER_POINTS', 'TEST', 'UPDATE');
  DBMS_OUTPUT.PUT_LINE('Before: the audit entry was written by user ' || v_user);
  DELETE FROM app_users WHERE user_id = v_user;
  SELECT COUNT(*) INTO n FROM audit_log WHERE record_key = 'TEST';
  SELECT COUNT(*) INTO m FROM audit_log WHERE record_key = 'TEST' AND changed_by IS NULL;
  DBMS_OUTPUT.PUT_LINE('After deleting the user: the audit entry still exists (' || n || ') and changed_by is NULL (' || m || ').');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Oracle answered: ' || SQLERRM);
    ROLLBACK;
END;
/

PROMPT
PROMPT All demonstrations were rolled back. The real data is unchanged:
COLUMN pdb_name FORMAT A34
COLUMN db_user  FORMAT A14
COLUMN run_time FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
SELECT (SELECT COUNT(*) FROM districts) AS districts, (SELECT COUNT(*) FROM water_points) AS water_points,
       (SELECT COUNT(*) FROM survey_observations) AS observations, (SELECT COUNT(*) FROM water_quality_results) AS results,
       (SELECT COUNT(*) FROM fault_reports) AS fault_reports FROM dual;
