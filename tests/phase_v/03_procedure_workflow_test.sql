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
  v_inspector app_users.user_id%TYPE; v_coordinator app_users.user_id%TYPE;
  v_technician technicians.technician_id%TYPE;
  v_fault fault_reports.fault_report_id%TYPE; v_inspection inspections.inspection_id%TYPE;
  v_work_order work_orders.work_order_id%TYPE; v_maintenance maintenance_records.maintenance_id%TYPE;
  v_point_status water_points.current_status%TYPE := 'Needs maintenance';
  v_report_status fault_reports.status%TYPE := 'Open';
  v_final_status work_orders.status%TYPE := 'Open';
BEGIN
  SAVEPOINT sp_workflow_test;
  SELECT water_point_id INTO v_point FROM (SELECT water_point_id FROM water_points WHERE is_active='Y' ORDER BY water_point_id) WHERE ROWNUM=1;
  SELECT user_id INTO v_inspector FROM (SELECT user_id FROM app_users WHERE role='Inspector' AND is_active='Y' ORDER BY user_id) WHERE ROWNUM=1;
  SELECT user_id INTO v_coordinator FROM (SELECT user_id FROM app_users WHERE role='Coordinator' AND is_active='Y' ORDER BY user_id) WHERE ROWNUM=1;
  SELECT technician_id INTO v_technician FROM (SELECT technician_id FROM technicians WHERE is_active='Y' ORDER BY technician_id) WHERE ROWNUM=1;

  pr_record_inspection(v_point,v_inspector,'Fault',TRUNC(SYSDATE),'Needs maintenance','Phase V test inspection',v_inspection,v_point_status);
  DBMS_OUTPUT.PUT_LINE('PASS inspection created; ID='||v_inspection);

  INSERT INTO fault_reports(water_point_id,registered_by,description,reporter_role,status)
  VALUES(v_point,v_coordinator,'Phase V test fault report','Caretaker','Open')
  RETURNING fault_report_id INTO v_fault;

  pr_open_work_order(v_fault,v_technician,v_work_order,v_report_status);
  DBMS_OUTPUT.PUT_LINE('PASS work order created; ID='||v_work_order||'; report status='||v_report_status);

  pr_record_maintenance(v_work_order,'Phase V test repair','Test part','Repaired',v_maintenance);
  DBMS_OUTPUT.PUT_LINE('PASS maintenance attempt created; ID='||v_maintenance);

  pr_verify_and_close(v_work_order,v_inspector,'Working','Phase V independent verification test',v_final_status);
  DBMS_OUTPUT.PUT_LINE('PASS independent verification; work-order status='||v_final_status);

  ROLLBACK TO sp_workflow_test;
  DBMS_OUTPUT.PUT_LINE('PASS: complete workflow rolled back; no test records retained.');
EXCEPTION WHEN OTHERS THEN ROLLBACK TO sp_workflow_test; DBMS_OUTPUT.PUT_LINE('FAIL workflow: '||SQLERRM); RAISE;
END;
/

-- Edge/invalid test: an unknown work-order ID must be rejected.
DECLARE v_id work_orders.work_order_id%TYPE; v_status work_orders.status%TYPE := 'Open'; v_inspector app_users.user_id%TYPE;
BEGIN
 SELECT user_id INTO v_inspector FROM (SELECT user_id FROM app_users WHERE role='Inspector' AND is_active='Y' ORDER BY user_id) WHERE ROWNUM=1;
 pr_verify_and_close(-999999,v_inspector,'Working','Invalid-ID test',v_status);
 RAISE_APPLICATION_ERROR(-20960,'FAIL: nonexistent work order was accepted.');
EXCEPTION WHEN OTHERS THEN
 IF SQLCODE=-20960 THEN RAISE; END IF;
 DBMS_OUTPUT.PUT_LINE('PASS invalid work order rejected: '||SQLERRM);
END;
/
