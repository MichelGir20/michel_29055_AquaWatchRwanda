-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : GROUP_NAME   (replace with your group name)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 02_create_user.sql
-- Purpose     : Task 2 - create the PDB admin user, grant DBA and prove the connection
-- Run as      : SYS AS SYSDBA, connected to the CDB root (service FREE)
-- Course      : INSY 8311 Database Development with PL/SQL, Phase III
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

DEFINE student_id = '29055'
DEFINE first_name = 'michel'
DEFINE project    = 'aquawatch'
DEFINE db_host    = 'localhost:1521'

-- Find the PDB created by 01_create_pdb.sql (its name always ends with _<id>_<first name>_<project>_db).
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM v$pdbs
   WHERE REGEXP_LIKE(name, '_&student_id._&first_name._&project._db$', 'i');
  IF v_count <> 1 THEN
    RAISE_APPLICATION_ERROR(-20010, 'Expected exactly one PDB ending in _&student_id._&first_name._&project._db, found ' || v_count || '. Run 01_create_pdb.sql first, and connect to the CDB root (service FREE).');
  END IF;
END;
/
COLUMN found_pdb NEW_VALUE pdb_name NOPRINT
SELECT LOWER(name) AS found_pdb FROM v$pdbs
 WHERE REGEXP_LIKE(name, '_&student_id._&first_name._&project._db$', 'i');
PROMPT Working in PDB: &pdb_name

-- Move into the PDB. Everything below is created inside the PDB only.
ALTER SESSION SET CONTAINER = &pdb_name;

-- Create (or reset) the admin user. Username: firstname_admin. Password: the first name (lab-only convention, never on a real system).
-- If you get ORA-28003 (password too weak), run once in the PDB:  ALTER PROFILE DEFAULT LIMIT PASSWORD_VERIFY_FUNCTION NULL;
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users WHERE username = 'MICHEL_ADMIN';
  IF v_count = 0 THEN
    EXECUTE IMMEDIATE 'CREATE USER michel_admin IDENTIFIED BY michel';
  ELSE
    EXECUTE IMMEDIATE 'ALTER USER michel_admin IDENTIFIED BY michel ACCOUNT UNLOCK';
  END IF;
END;
/
GRANT DBA TO michel_admin;

-- Prove the connection: log in as the new user, straight to the PDB.
CONNECT michel_admin/michel@//&db_host/&pdb_name
COLUMN pdb_name   FORMAT A34
COLUMN db_user    FORMAT A18
COLUMN run_time   FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
