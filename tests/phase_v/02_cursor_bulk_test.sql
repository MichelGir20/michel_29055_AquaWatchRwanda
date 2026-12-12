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
DECLARE v_updated NUMBER; v_before NUMBER; v_after NUMBER;
BEGIN
  SAVEPOINT sp_cursor_bulk_test;
  SELECT COUNT(*) INTO v_before FROM fault_reports
   WHERE status IN ('Open','Awaiting assignment','In progress');
  pr_refresh_fault_priorities(v_updated);
  SELECT COUNT(*) INTO v_after FROM fault_reports
   WHERE status IN ('Open','Awaiting assignment','In progress');
  DBMS_OUTPUT.PUT_LINE('Open/active reports before: '||v_before);
  DBMS_OUTPUT.PUT_LINE('Open/active reports after: '||v_after);
  DBMS_OUTPUT.PUT_LINE('Rows updated by explicit cursor + BULK COLLECT + FORALL: '||v_updated);
  IF v_before <> v_after THEN RAISE_APPLICATION_ERROR(-20970,'Active report count unexpectedly changed.'); END IF;
  ROLLBACK TO sp_cursor_bulk_test;
  DBMS_OUTPUT.PUT_LINE('PASS: bulk priority refresh executed; updates rolled back.');
EXCEPTION WHEN OTHERS THEN ROLLBACK TO sp_cursor_bulk_test; RAISE;
END;
/
