-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (WED)
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : VI - Advanced Programming and Auditing
-- Script      : 05_compound_water_points_trigger.sql
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- Purpose     : Compound trigger with statement state and row counting.
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE TRIGGER trg_water_points_policy_ct
FOR INSERT OR UPDATE OR DELETE ON water_points
COMPOUND TRIGGER

  g_operation VARCHAR2(10);
  g_rows_affected PLS_INTEGER := 0;
  g_error_message VARCHAR2(1000);

  BEFORE STATEMENT IS
  BEGIN
    IF INSERTING THEN g_operation := 'INSERT';
    ELSIF UPDATING THEN g_operation := 'UPDATE';
    ELSE g_operation := 'DELETE';
    END IF;

    IF pkg_aquawatch_phase6.fn_is_restricted_day() = 'Y' THEN
      g_error_message := 'AquaWatch policy: ' || g_operation ||
        ' on WATER_POINTS is denied on Monday-Friday and registered public holidays. ' ||
        'DML is permitted on non-holiday Saturdays and Sundays only.';
      pkg_aquawatch_phase6.log_dml_attempt(
        'WATER_POINTS',g_operation,'DENIED',g_error_message);
      RAISE_APPLICATION_ERROR(-20061,g_error_message);
    ELSE
      -- Record the policy decision before row processing so it survives
      -- a later constraint failure. ALLOWED means date-policy passed.
      pkg_aquawatch_phase6.log_dml_attempt(
        'WATER_POINTS',g_operation,'ALLOWED',
        'Date policy passed; later constraints may still reject the statement.');
    END IF;
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    g_rows_affected := g_rows_affected + 1;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    -- The shared compound-trigger state gives one count for the entire DML
    -- statement. The ALLOWED audit row was already safely committed above.
    DBMS_OUTPUT.PUT_LINE(
      'WATER_POINTS ' || g_operation ||
      ' statement completed; rows processed=' || g_rows_affected);
  END AFTER STATEMENT;

END trg_water_points_policy_ct;
/

SHOW ERRORS TRIGGER trg_water_points_policy_ct
