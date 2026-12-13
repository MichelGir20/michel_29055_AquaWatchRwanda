-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (WED)
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : VI - Advanced Programming and Auditing
-- Script      : 02_pkg_aquawatch_phase6.sql
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- Purpose     : Central date-policy function and autonomous audit logger.
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PACKAGE pkg_aquawatch_phase6 AS
  FUNCTION fn_is_restricted_day(
    p_check_date IN DATE DEFAULT NULL
  ) RETURN CHAR;

  PROCEDURE log_dml_attempt(
    p_table_name    IN VARCHAR2,
    p_operation     IN VARCHAR2,
    p_result        IN VARCHAR2,
    p_error_message IN VARCHAR2 DEFAULT NULL,
    p_rows_affected IN NUMBER DEFAULT NULL
  );
END pkg_aquawatch_phase6;
/

CREATE OR REPLACE PACKAGE BODY pkg_aquawatch_phase6 AS

  FUNCTION fn_is_restricted_day(
    p_check_date IN DATE DEFAULT NULL
  ) RETURN CHAR
  IS
    v_check_date DATE := TRUNC(NVL(p_check_date, SYSDATE));
    v_override   VARCHAR2(10);
    v_day_name   VARCHAR2(3);
    v_holiday_count PLS_INTEGER;
  BEGIN
    -- Triggers call the function without an argument. During controlled tests,
    -- only the trusted MICHEL_ADMIN test package can set this session context.
    IF p_check_date IS NULL THEN
      v_override := SYS_CONTEXT('AQUAWATCH_TEST_CTX','TEST_DATE');
      IF v_override IS NOT NULL THEN
        v_check_date := TO_DATE(v_override,'YYYY-MM-DD');
      END IF;
    END IF;

    v_check_date := TRUNC(v_check_date);
    v_day_name := UPPER(TO_CHAR(
      v_check_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH'));

    -- NLS-independent weekday test: Monday through Friday are restricted.
    IF v_day_name IN ('MON','TUE','WED','THU','FRI') THEN
      RETURN 'Y';
    END IF;

    -- A registered public holiday is restricted even if it falls on a weekend.
    SELECT COUNT(*)
      INTO v_holiday_count
      FROM holidays h
     WHERE h.holiday_date >= v_check_date
       AND h.holiday_date < v_check_date + 1;

    RETURN CASE WHEN v_holiday_count > 0 THEN 'Y' ELSE 'N' END;
  END fn_is_restricted_day;


  PROCEDURE log_dml_attempt(
    p_table_name    IN VARCHAR2,
    p_operation     IN VARCHAR2,
    p_result        IN VARCHAR2,
    p_error_message IN VARCHAR2 DEFAULT NULL,
    p_rows_affected IN NUMBER DEFAULT NULL
  )
  IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO dml_attempt_audit (
      db_user, attempted_at, table_name, operation, result,
      error_message, rows_affected, session_id, client_identifier
    )
    VALUES (
      SYS_CONTEXT('USERENV','SESSION_USER'),
      SYSTIMESTAMP,
      UPPER(p_table_name),
      UPPER(p_operation),
      UPPER(p_result),
      SUBSTR(p_error_message,1,1000),
      p_rows_affected,
      SYS_CONTEXT('USERENV','SID'),
      SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER')
    );

    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END log_dml_attempt;

END pkg_aquawatch_phase6;
/

SHOW ERRORS PACKAGE pkg_aquawatch_phase6
SHOW ERRORS PACKAGE BODY pkg_aquawatch_phase6

-- The function uses a half-open date range, so time components cannot cause
-- a holiday match to be missed. Holiday dates are not hard-coded in PL/SQL.
SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_name = 'PKG_AQUAWATCH_PHASE6'
 ORDER BY object_type;
