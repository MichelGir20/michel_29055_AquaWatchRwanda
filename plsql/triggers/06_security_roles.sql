-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (WED)
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : VI - Advanced Programming and Auditing
-- Script      : 06_security_roles.sql
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- Purpose     : Least-privilege database roles for employees, auditors
--               and the administrator responsible for holiday maintenance.
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- Run once as MICHEL_ADMIN. Assign these roles to real employee accounts
-- through the DBA after those accounts have been created.
CREATE ROLE aquawatch_employee_role;
CREATE ROLE aquawatch_auditor_role;
CREATE ROLE aquawatch_holiday_admin_role;
CREATE ROLE aquawatch_readonly_role;

-- Employees may read and perform operational DML. Triggers enforce the date rule.
GRANT SELECT, INSERT, UPDATE, DELETE ON water_points TO aquawatch_employee_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON fault_reports TO aquawatch_employee_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON inspections TO aquawatch_employee_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON work_orders TO aquawatch_employee_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON maintenance_records TO aquawatch_employee_role;

-- Auditors can inspect the policy log and holiday calendar, but cannot alter them.
GRANT SELECT ON dml_attempt_audit TO aquawatch_auditor_role;
GRANT SELECT ON holidays TO aquawatch_auditor_role;

-- Only a designated holiday administrator should maintain holiday dates.
GRANT SELECT, INSERT, UPDATE, DELETE ON holidays TO aquawatch_holiday_admin_role;

-- Demonstration role: SELECT only; it receives no operational DML grants.
GRANT SELECT ON water_points TO aquawatch_readonly_role;
GRANT SELECT ON fault_reports TO aquawatch_readonly_role;
GRANT SELECT ON inspections TO aquawatch_readonly_role;
GRANT SELECT ON work_orders TO aquawatch_readonly_role;
GRANT SELECT ON maintenance_records TO aquawatch_readonly_role;

-- No employee/auditor role receives DML on DML_ATTEMPT_AUDIT or AUDIT_LOG.
-- Do not grant DBA, CREATE ANY TRIGGER, ALTER ANY TABLE, or ownership of
-- protected tables to ordinary employee accounts.
-- Do not grant EXECUTE on PKG_AQUAWATCH_TEST_CONTROL to employee roles.

PROMPT Role grants completed. Assign roles to named database accounts separately.
SELECT grantee, table_name, privilege
  FROM user_tab_privs_made
 WHERE grantee IN (
   'AQUAWATCH_EMPLOYEE_ROLE','AQUAWATCH_AUDITOR_ROLE',
   'AQUAWATCH_HOLIDAY_ADMIN_ROLE','AQUAWATCH_READONLY_ROLE')
 ORDER BY grantee, table_name, privilege;
