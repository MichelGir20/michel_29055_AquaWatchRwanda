-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (as recorded in Phase IV scripts)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and Maintenance Prioritization System
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
SET SERVEROUTPUT ON
DECLARE
  v_point water_points.water_point_id%TYPE;
  v_district districts.district_name%TYPE;
  v_tech technicians.technician_id%TYPE;
  v_score NUMBER; v_priority NUMBER; v_rate NUMBER; v_count NUMBER;
BEGIN
  SELECT water_point_id INTO v_point FROM (
    SELECT water_point_id FROM survey_observations GROUP BY water_point_id ORDER BY water_point_id
  ) WHERE ROWNUM = 1;
  SELECT district_name INTO v_district FROM (SELECT district_name FROM districts ORDER BY district_name) WHERE ROWNUM=1;
  SELECT technician_id INTO v_tech FROM (SELECT technician_id FROM technicians ORDER BY technician_id) WHERE ROWNUM=1;
  v_score := fn_service_score(v_point);
  v_priority := fn_priority_score(v_point);
  v_rate := fn_functionality_rate(v_district);
  v_count := fn_open_work_order_count(v_tech);
  DBMS_OUTPUT.PUT_LINE('PASS standalone FN_SERVICE_SCORE='||v_score);
  DBMS_OUTPUT.PUT_LINE('PASS standalone FN_PRIORITY_SCORE='||v_priority);
  DBMS_OUTPUT.PUT_LINE('PASS standalone FN_FUNCTIONALITY_RATE('||v_district||')='||v_rate||'%');
  DBMS_OUTPUT.PUT_LINE('PASS standalone FN_OPEN_WORK_ORDER_COUNT='||v_count);
  IF v_score < 0 OR v_score > 8 THEN RAISE_APPLICATION_ERROR(-20981,'Service score outside 0..8.'); END IF;
  IF v_priority < 0 OR v_priority > 10 THEN RAISE_APPLICATION_ERROR(-20982,'Priority score outside expected 0..10.'); END IF;
  IF v_rate < 0 OR v_rate > 100 THEN RAISE_APPLICATION_ERROR(-20983,'Functionality rate outside 0..100.'); END IF;
END;
/

-- Invalid district: the function must raise the documented application error.
DECLARE v_result NUMBER;
BEGIN
  v_result := fn_functionality_rate('ZZZ_INVALID_DISTRICT');
  RAISE_APPLICATION_ERROR(-20984,'FAIL: invalid district was accepted.');
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE = -20984 THEN RAISE; END IF;
  DBMS_OUTPUT.PUT_LINE('PASS invalid district rejected: '||SQLERRM);
END;
/

-- Invalid water-point ID: service-score lookup must fail clearly.
DECLARE v_result NUMBER;
BEGIN
  v_result := fn_service_score('ZZZ_INVALID_WATER_POINT');
  RAISE_APPLICATION_ERROR(-20985,'FAIL: invalid water point was accepted.');
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE = -20985 THEN RAISE; END IF;
  DBMS_OUTPUT.PUT_LINE('PASS invalid water point rejected: '||SQLERRM);
END;
/

-- Invalid technician ID: workload lookup must fail clearly.
DECLARE v_result NUMBER;
BEGIN
  v_result := fn_open_work_order_count(-999999);
  RAISE_APPLICATION_ERROR(-20986,'FAIL: invalid technician was accepted.');
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE = -20986 THEN RAISE; END IF;
  DBMS_OUTPUT.PUT_LINE('PASS invalid technician rejected: '||SQLERRM);
END;
/
