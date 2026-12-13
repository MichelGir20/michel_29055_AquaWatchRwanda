-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (WED)
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : VI - Advanced Programming and Auditing
-- Script      : 04_simple_triggers.sql
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- Purpose     : Simple statement triggers for four operational tables.
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- These are BEFORE STATEMENT triggers. ALLOWED means the date policy passed,
-- not that every later constraint/business validation or outer COMMIT succeeds.
-- Logging in this section ensures even a later constraint failure is recorded.

CREATE OR REPLACE TRIGGER trg_fault_reports_policy
BEFORE INSERT OR UPDATE OR DELETE ON fault_reports
DECLARE
  v_operation VARCHAR2(10);
  v_message   VARCHAR2(1000);
BEGIN
  IF INSERTING THEN v_operation := 'INSERT';
  ELSIF UPDATING THEN v_operation := 'UPDATE';
  ELSE v_operation := 'DELETE';
  END IF;

  IF pkg_aquawatch_phase6.fn_is_restricted_day() = 'Y' THEN
    v_message := 'AquaWatch policy: ' || v_operation ||
      ' on FAULT_REPORTS is denied on Monday-Friday and registered public holidays. ' ||
      'DML is permitted on non-holiday Saturdays and Sundays only.';
    pkg_aquawatch_phase6.log_dml_attempt(
      'FAULT_REPORTS',v_operation,'DENIED',v_message);
    RAISE_APPLICATION_ERROR(-20061,v_message);
  ELSE
    pkg_aquawatch_phase6.log_dml_attempt(
      'FAULT_REPORTS',v_operation,'ALLOWED',
      'Date policy passed; later constraints may still reject the statement.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_inspections_policy
BEFORE INSERT OR UPDATE OR DELETE ON inspections
DECLARE
  v_operation VARCHAR2(10);
  v_message   VARCHAR2(1000);
BEGIN
  IF INSERTING THEN v_operation := 'INSERT';
  ELSIF UPDATING THEN v_operation := 'UPDATE';
  ELSE v_operation := 'DELETE';
  END IF;

  IF pkg_aquawatch_phase6.fn_is_restricted_day() = 'Y' THEN
    v_message := 'AquaWatch policy: ' || v_operation ||
      ' on INSPECTIONS is denied on Monday-Friday and registered public holidays. ' ||
      'DML is permitted on non-holiday Saturdays and Sundays only.';
    pkg_aquawatch_phase6.log_dml_attempt(
      'INSPECTIONS',v_operation,'DENIED',v_message);
    RAISE_APPLICATION_ERROR(-20061,v_message);
  ELSE
    pkg_aquawatch_phase6.log_dml_attempt(
      'INSPECTIONS',v_operation,'ALLOWED',
      'Date policy passed; later constraints may still reject the statement.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_work_orders_policy
BEFORE INSERT OR UPDATE OR DELETE ON work_orders
DECLARE
  v_operation VARCHAR2(10);
  v_message   VARCHAR2(1000);
BEGIN
  IF INSERTING THEN v_operation := 'INSERT';
  ELSIF UPDATING THEN v_operation := 'UPDATE';
  ELSE v_operation := 'DELETE';
  END IF;

  IF pkg_aquawatch_phase6.fn_is_restricted_day() = 'Y' THEN
    v_message := 'AquaWatch policy: ' || v_operation ||
      ' on WORK_ORDERS is denied on Monday-Friday and registered public holidays. ' ||
      'DML is permitted on non-holiday Saturdays and Sundays only.';
    pkg_aquawatch_phase6.log_dml_attempt(
      'WORK_ORDERS',v_operation,'DENIED',v_message);
    RAISE_APPLICATION_ERROR(-20061,v_message);
  ELSE
    pkg_aquawatch_phase6.log_dml_attempt(
      'WORK_ORDERS',v_operation,'ALLOWED',
      'Date policy passed; later constraints may still reject the statement.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_maintenance_policy
BEFORE INSERT OR UPDATE OR DELETE ON maintenance_records
DECLARE
  v_operation VARCHAR2(10);
  v_message   VARCHAR2(1000);
BEGIN
  IF INSERTING THEN v_operation := 'INSERT';
  ELSIF UPDATING THEN v_operation := 'UPDATE';
  ELSE v_operation := 'DELETE';
  END IF;

  IF pkg_aquawatch_phase6.fn_is_restricted_day() = 'Y' THEN
    v_message := 'AquaWatch policy: ' || v_operation ||
      ' on MAINTENANCE_RECORDS is denied on Monday-Friday and registered public holidays. ' ||
      'DML is permitted on non-holiday Saturdays and Sundays only.';
    pkg_aquawatch_phase6.log_dml_attempt(
      'MAINTENANCE_RECORDS',v_operation,'DENIED',v_message);
    RAISE_APPLICATION_ERROR(-20061,v_message);
  ELSE
    pkg_aquawatch_phase6.log_dml_attempt(
      'MAINTENANCE_RECORDS',v_operation,'ALLOWED',
      'Date policy passed; later constraints may still reject the statement.');
  END IF;
END;
/

SHOW ERRORS TRIGGER trg_fault_reports_policy
SHOW ERRORS TRIGGER trg_inspections_policy
SHOW ERRORS TRIGGER trg_work_orders_policy
SHOW ERRORS TRIGGER trg_maintenance_policy
