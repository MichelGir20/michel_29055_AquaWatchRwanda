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

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') AS schema_name FROM dual;

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN ('PKG_AQUAWATCH','PR_RECORD_INSPECTION','PR_OPEN_WORK_ORDER',
 'PR_RECORD_MAINTENANCE','PR_REFRESH_FAULT_PRIORITIES','PR_VERIFY_AND_CLOSE',
 'FN_SERVICE_SCORE','FN_FUNCTIONALITY_RATE','FN_PRIORITY_SCORE','FN_OPEN_WORK_ORDER_COUNT')
ORDER BY object_type, object_name;

SELECT name, type, line, position, text FROM user_errors
WHERE name IN ('PKG_AQUAWATCH','PR_RECORD_INSPECTION','PR_OPEN_WORK_ORDER',
 'PR_RECORD_MAINTENANCE','PR_REFRESH_FAULT_PRIORITIES','PR_VERIFY_AND_CLOSE',
 'FN_SERVICE_SCORE','FN_FUNCTIONALITY_RATE','FN_PRIORITY_SCORE','FN_OPEN_WORK_ORDER_COUNT')
ORDER BY name, type, sequence;

DECLARE v_invalid NUMBER; v_errors NUMBER;
BEGIN
 SELECT COUNT(*) INTO v_invalid FROM user_objects
 WHERE object_name IN ('PKG_AQUAWATCH','PR_RECORD_INSPECTION','PR_OPEN_WORK_ORDER',
 'PR_RECORD_MAINTENANCE','PR_REFRESH_FAULT_PRIORITIES','PR_VERIFY_AND_CLOSE',
 'FN_SERVICE_SCORE','FN_FUNCTIONALITY_RATE','FN_PRIORITY_SCORE','FN_OPEN_WORK_ORDER_COUNT')
 AND status <> 'VALID';
 SELECT COUNT(*) INTO v_errors FROM user_errors
 WHERE name IN ('PKG_AQUAWATCH','PR_RECORD_INSPECTION','PR_OPEN_WORK_ORDER',
 'PR_RECORD_MAINTENANCE','PR_REFRESH_FAULT_PRIORITIES','PR_VERIFY_AND_CLOSE',
 'FN_SERVICE_SCORE','FN_FUNCTIONALITY_RATE','FN_PRIORITY_SCORE','FN_OPEN_WORK_ORDER_COUNT');
 IF v_invalid > 0 OR v_errors > 0 THEN
   RAISE_APPLICATION_ERROR(-20990,'Compile check failed. Inspect USER_OBJECTS and USER_ERRORS.');
 END IF;
 DBMS_OUTPUT.PUT_LINE('PASS: all 11 expected PL/SQL objects are VALID; USER_ERRORS is empty.');
END;
/
