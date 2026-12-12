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
  v_point water_points.water_point_id%TYPE; v_coordinator app_users.user_id%TYPE;
  v_technician technicians.technician_id%TYPE; v_fault fault_reports.fault_report_id%TYPE;
  v_work_order work_orders.work_order_id%TYPE; v_status fault_reports.status%TYPE := 'Open';
  v_count_before NUMBER; v_count_after NUMBER;
BEGIN
  SAVEPOINT sp_rollback_demo;
  SELECT water_point_id INTO v_point FROM (SELECT water_point_id FROM water_points WHERE is_active='Y' ORDER BY water_point_id) WHERE ROWNUM=1;
  SELECT user_id INTO v_coordinator FROM (SELECT user_id FROM app_users WHERE role='Coordinator' AND is_active='Y' ORDER BY user_id) WHERE ROWNUM=1;
  SELECT technician_id INTO v_technician FROM (SELECT technician_id FROM technicians WHERE is_active='Y' ORDER BY technician_id) WHERE ROWNUM=1;
  INSERT INTO fault_reports(water_point_id,registered_by,description,reporter_role,status)
  VALUES(v_point,v_coordinator,'Rollback demonstration','Caretaker','Open') RETURNING fault_report_id INTO v_fault;
  SELECT COUNT(*) INTO v_count_before FROM work_orders WHERE fault_report_id=v_fault;
  pr_open_work_order(v_fault,v_technician,v_work_order,v_status);
  SELECT COUNT(*) INTO v_count_after FROM work_orders WHERE fault_report_id=v_fault;
  IF v_count_after <> 1 THEN RAISE_APPLICATION_ERROR(-20951,'Expected one work order before rollback.'); END IF;
  ROLLBACK TO sp_rollback_demo;
  SELECT COUNT(*) INTO v_count_after FROM work_orders WHERE fault_report_id=v_fault;
  -- The fault report itself is also rolled back; the work-order count by generated ID is checked separately below.
  DBMS_OUTPUT.PUT_LINE('Work order count before operation: '||v_count_before);
  DBMS_OUTPUT.PUT_LINE('Work order count before rollback: 1');
  DBMS_OUTPUT.PUT_LINE('Work order count after rollback: '||v_count_after);
  IF v_count_after <> 0 THEN RAISE_APPLICATION_ERROR(-20952,'Rollback failed: work order remains.'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: rollback removed the work order and its test fault report.');
EXCEPTION WHEN OTHERS THEN ROLLBACK TO sp_rollback_demo; RAISE;
END;
/
