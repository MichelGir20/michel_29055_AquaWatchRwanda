-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (WED)
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : VI - Advanced Programming and Auditing
-- Script      : phase6_audit_queries.sql
-- Run as      : MICHEL_ADMIN or an account with AQUAWATCH_AUDITOR_ROLE
-- Purpose     : Inspect policy attempts, outcomes, holidays and role grants.
-- =====================================================================
SET LINESIZE 220
SET PAGESIZE 100

-- 1. Latest policy attempts, including denied attempts.
SELECT attempt_id,
       db_user,
       TO_CHAR(attempted_at,'YYYY-MM-DD HH24:MI:SS.FF3 TZH:TZM') AS attempted_at,
       table_name,
       operation,
       result,
       rows_affected,
       error_message
  FROM dml_attempt_audit
 ORDER BY attempt_id DESC;

-- 2. Count allowed and denied attempts by table and operation.
SELECT table_name, operation, result, COUNT(*) AS attempts
  FROM dml_attempt_audit
 GROUP BY table_name, operation, result
 ORDER BY table_name, operation, result;

-- 3. Upcoming-month holiday calendar. ADD_MONTHS handles December/January.
SELECT holiday_date, holiday_name
  FROM holidays
 WHERE holiday_date >= ADD_MONTHS(TRUNC(SYSDATE,'MM'),1)
   AND holiday_date <  ADD_MONTHS(TRUNC(SYSDATE,'MM'),2)
 ORDER BY holiday_date;

-- 4. Confirm session identity and PDB for screenshot evidence.
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       SYS_CONTEXT('USERENV','SID') AS session_id,
       SYSTIMESTAMP AS captured_at
  FROM dual;

-- 5. Verify policy trigger status.
SELECT trigger_name, table_name, status, trigger_type, triggering_event
  FROM user_triggers
 WHERE trigger_name LIKE 'TRG\_%\_POLICY%'
 ORDER BY table_name, trigger_name;
