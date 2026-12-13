-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (WED)
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : VI - Advanced Programming and Auditing
-- Script      : 07_policy_trigger_tests.sql
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- Purpose     : Test weekday denial, weekend allowance, holiday denial,
--               and policy audit persistence across five protected tables.
-- =====================================================================
SET SERVEROUTPUT ON SIZE UNLIMITED
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
  v_weekday DATE;
  v_saturday DATE;
  v_holiday DATE;
  v_village_id villages.village_id%TYPE;
  v_technology_id technologies.technology_id%TYPE;
  v_test_id water_points.water_point_id%TYPE :=
    'PH6_' || TO_CHAR(SYSTIMESTAMP,'YYMMDDHH24MISSFF3');
  v_sql VARCHAR2(1000);
  v_denied PLS_INTEGER := 0;
  v_expected PLS_INTEGER := 0;
  v_unexpected PLS_INTEGER := 0;

  PROCEDURE expect_denial(p_sql IN VARCHAR2, p_label IN VARCHAR2) IS
  BEGIN
    v_expected := v_expected + 1;
    BEGIN
      EXECUTE IMMEDIATE p_sql;
      DBMS_OUTPUT.PUT_LINE('FAIL - Expected denial: ' || p_label);
      v_unexpected := v_unexpected + 1;
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE = -20061 THEN
          v_denied := v_denied + 1;
          DBMS_OUTPUT.PUT_LINE('PASS - Denied as expected: ' || p_label ||
                               ' (' || SQLCODE || ')');
        ELSE
          DBMS_OUTPUT.PUT_LINE('FAIL - Unexpected error for ' || p_label ||
                               ': ' || SQLERRM);
          v_unexpected := v_unexpected + 1;
        END IF;
    END;
  END;

  PROCEDURE expect_allowed(p_sql IN VARCHAR2, p_label IN VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    DBMS_OUTPUT.PUT_LINE('PASS - Date policy allowed: ' || p_label);
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('FAIL - Expected allowed: ' || p_label ||
                           ' (' || SQLCODE || ') ' || SQLERRM);
      v_unexpected := v_unexpected + 1;
  END;

BEGIN
  -- Find the next Monday and Saturday relative to today's date.
  v_weekday := NEXT_DAY(TRUNC(SYSDATE)-1,'MONDAY');
  v_saturday := NEXT_DAY(TRUNC(SYSDATE)-1,'SATURDAY');

  -- Register the first Saturday of the upcoming month as a test holiday. This
  -- proves that a weekend date is still denied when it is in HOLIDAYS.
  v_holiday := NEXT_DAY(ADD_MONTHS(TRUNC(SYSDATE,'MM'),1)-1,'SATURDAY');
  DELETE FROM holidays WHERE holiday_date = TRUNC(v_holiday);
  INSERT INTO holidays(holiday_date,holiday_name)
  VALUES(TRUNC(v_holiday),'PHASE VI CONTROLLED TEST HOLIDAY');
  COMMIT;

  DBMS_OUTPUT.PUT_LINE('PDB=' || SYS_CONTEXT('USERENV','CON_NAME'));
  DBMS_OUTPUT.PUT_LINE('DB USER=' || SYS_CONTEXT('USERENV','SESSION_USER'));
  DBMS_OUTPUT.PUT_LINE('Simulated weekday=' || TO_CHAR(v_weekday,'YYYY-MM-DD'));
  DBMS_OUTPUT.PUT_LINE('Simulated Saturday=' || TO_CHAR(v_saturday,'YYYY-MM-DD'));
  DBMS_OUTPUT.PUT_LINE('Simulated holiday=' || TO_CHAR(v_holiday,'YYYY-MM-DD'));

  -- On a simulated weekday, all three operations are denied on every protected table.
  pkg_aquawatch_test_control.set_test_date(v_weekday);

  expect_denial('INSERT INTO water_points(water_point_id) VALUES (''PH6_DENY'')',
                'WATER_POINTS INSERT weekday');
  expect_denial('UPDATE water_points SET current_status=current_status WHERE 1=0',
                'WATER_POINTS UPDATE weekday');
  expect_denial('DELETE FROM water_points WHERE 1=0',
                'WATER_POINTS DELETE weekday');

  expect_denial('INSERT INTO fault_reports(description) VALUES (''x'')',
                'FAULT_REPORTS INSERT weekday');
  expect_denial('UPDATE fault_reports SET description=description WHERE 1=0',
                'FAULT_REPORTS UPDATE weekday');
  expect_denial('DELETE FROM fault_reports WHERE 1=0',
                'FAULT_REPORTS DELETE weekday');

  expect_denial('INSERT INTO inspections(notes) VALUES (''x'')',
                'INSPECTIONS INSERT weekday');
  expect_denial('UPDATE inspections SET notes=notes WHERE 1=0',
                'INSPECTIONS UPDATE weekday');
  expect_denial('DELETE FROM inspections WHERE 1=0',
                'INSPECTIONS DELETE weekday');

  expect_denial('INSERT INTO work_orders(reopen_reason) VALUES (''x'')',
                'WORK_ORDERS INSERT weekday');
  expect_denial('UPDATE work_orders SET status=status WHERE 1=0',
                'WORK_ORDERS UPDATE weekday');
  expect_denial('DELETE FROM work_orders WHERE 1=0',
                'WORK_ORDERS DELETE weekday');

  expect_denial('INSERT INTO maintenance_records(work_performed) VALUES (''x'')',
                'MAINTENANCE_RECORDS INSERT weekday');
  expect_denial('UPDATE maintenance_records SET work_performed=work_performed WHERE 1=0',
                'MAINTENANCE_RECORDS UPDATE weekday');
  expect_denial('DELETE FROM maintenance_records WHERE 1=0',
                'MAINTENANCE_RECORDS DELETE weekday');

  -- On a simulated Saturday, insert, update and delete one valid test water point.
  SELECT MIN(village_id) INTO v_village_id FROM villages;
  SELECT MIN(technology_id) INTO v_technology_id FROM technologies;
  pkg_aquawatch_test_control.set_test_date(v_saturday);

  INSERT INTO water_points(
    water_point_id,village_id,technology_id,latitude,longitude,
    current_status,is_active
  ) VALUES (
    v_test_id,v_village_id,v_technology_id,-2,29,'Unknown','Y'
  );
  DBMS_OUTPUT.PUT_LINE('PASS - WATER_POINTS INSERT weekend');
  UPDATE water_points
     SET current_status='Functional'
   WHERE water_point_id=v_test_id;
  DBMS_OUTPUT.PUT_LINE('PASS - WATER_POINTS UPDATE weekend');
  DELETE FROM water_points WHERE water_point_id=v_test_id;
  DBMS_OUTPUT.PUT_LINE('PASS - WATER_POINTS DELETE weekend');

  -- On a registered holiday, INSERT is denied even if the chosen date is Saturday/Sunday.
  pkg_aquawatch_test_control.set_test_date(v_holiday);
  expect_denial('INSERT INTO water_points(water_point_id) VALUES (''PH6_HOLIDAY_DENY'')',
                'WATER_POINTS INSERT holiday');

  pkg_aquawatch_test_control.clear_test_date;
  COMMIT;

  DBMS_OUTPUT.PUT_LINE('Expected-denial checks=' || v_expected);
  DBMS_OUTPUT.PUT_LINE('Denied checks observed=' || v_denied);
  DBMS_OUTPUT.PUT_LINE('Unexpected outcomes=' || v_unexpected);

  IF v_unexpected > 0 OR v_denied <> v_expected THEN
    RAISE_APPLICATION_ERROR(-20070,'One or more Phase VI policy tests failed.');
  END IF;

EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    BEGIN
      pkg_aquawatch_test_control.clear_test_date;
    EXCEPTION WHEN OTHERS THEN NULL;
    END;
    RAISE;
END;
/

-- Audit review: all statement-level policy decisions from this test session.
SELECT attempt_id, db_user, table_name, operation, result,
       attempted_at, error_message, rows_affected
  FROM dml_attempt_audit
 WHERE db_user = SYS_CONTEXT('USERENV','SESSION_USER')
   AND attempted_at > SYSTIMESTAMP - INTERVAL '1' HOUR
 ORDER BY attempt_id;
