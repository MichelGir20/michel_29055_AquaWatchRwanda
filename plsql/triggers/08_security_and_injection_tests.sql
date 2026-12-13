-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (WED)
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : VI - Advanced Programming and Auditing
-- Script      : 08_security_and_injection_tests.sql
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- Purpose     : Demonstrate bind-variable SQL injection protection and
--               verify role privilege boundaries.
-- =====================================================================
SET SERVEROUTPUT ON
SET FEEDBACK ON
SET VERIFY OFF

-- SQL injection demonstration:
-- The payload is bound as one value; it is not concatenated into SQL text.
VARIABLE v_username VARCHAR2(100)
EXEC :v_username := ''' OR ''1''=''1';

SELECT user_id, username, full_name
  FROM app_users
 WHERE username = :v_username;

-- Expected: zero rows unless an account literally has that exact username.
-- It must NOT return every APP_USERS row.

-- Confirm the demonstration read-only role has no DML grant.
SELECT grantee, table_name, privilege
  FROM user_tab_privs_made
 WHERE grantee = 'AQUAWATCH_READONLY_ROLE'
 ORDER BY table_name, privilege;

-- To test a real privilege failure, create a dedicated account using a
-- password you choose locally (do not put a password in GitHub):
--   CREATE USER aw_readonly_demo IDENTIFIED BY "<choose-a-strong-local-password>";
--   GRANT CREATE SESSION TO aw_readonly_demo;
--   GRANT aquawatch_readonly_role TO aw_readonly_demo;
-- Connect as AW_READONLY_DEMO and run:
--   INSERT INTO michel_admin.water_points(water_point_id) VALUES ('INJECTION_TEST');
-- Expected: ORA-01031: insufficient privileges.
-- Do not grant this user DBA or object ownership.
