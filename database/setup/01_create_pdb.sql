-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed   (Wednesday group)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 01_create_pdb.sql
-- Purpose     : Task 1 - create the pluggable database, open it and save its state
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

-- Pattern: GroupName_StudentID_FirstName_ProjectName_DB (lowercase, max 30 characters).
DEFINE group_name = 'wed'
DEFINE student_id = '29055'
DEFINE first_name = 'michel'
DEFINE project    = 'aquawatch'
DEFINE db_host    = 'localhost:1521'
DEFINE pdb_name   = '&group_name._&student_id._&first_name._&project._db'

-- 1. Check the name and the connection before creating anything.
DECLARE
  v_name CONSTANT VARCHAR2(200) := '&pdb_name';
BEGIN
  IF '&group_name' = 'GROUP_NAME' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Edit the DEFINE group_name line first: use your group name in lowercase.');
  END IF;
  IF NOT REGEXP_LIKE(v_name, '^[a-z][a-z0-9_]*$') THEN
    RAISE_APPLICATION_ERROR(-20002, 'Use lowercase letters, digits and underscores only, starting with a letter: ' || v_name);
  END IF;
  IF LENGTH(v_name) > 30 THEN
    RAISE_APPLICATION_ERROR(-20003, 'The name has ' || LENGTH(v_name) || ' characters; the limit is 30. Shorten the project name.');
  END IF;
  IF SYS_CONTEXT('USERENV','CON_NAME') <> 'CDB$ROOT' THEN
    RAISE_APPLICATION_ERROR(-20004, 'Connect to the CDB root (service FREE), not to a PDB.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PDB name OK: ' || v_name || ' (' || LENGTH(v_name) || ' characters)');
END;
/

-- 2. Create the PDB. ADMIN USER is required by the syntax; the real project admin is created in 02_create_user.sql.
--    If Oracle Managed Files are on, no file mapping is needed. Otherwise the files are copied from the seed folder to a new folder.
DECLARE
  v_name CONSTANT VARCHAR2(30) := '&pdb_name';
  v_oft  VARCHAR2(512);
  v_seed VARCHAR2(1024);
  v_dir  VARCHAR2(1024);
  v_new  VARCHAR2(1024);
  v_sql  VARCHAR2(4000);
BEGIN
  SELECT value INTO v_oft FROM v$parameter WHERE name = 'db_create_file_dest';
  v_sql := 'CREATE PLUGGABLE DATABASE ' || v_name || ' ADMIN USER pdb_adm IDENTIFIED BY "Pdb_Adm#2026"';
  IF v_oft IS NULL THEN
    SELECT name INTO v_seed FROM v$datafile
     WHERE con_id = 2 AND REGEXP_LIKE(name, 'system[^/\\]*$', 'i') AND ROWNUM = 1;
    v_dir := SUBSTR(v_seed, 1, GREATEST(INSTR(v_seed, '/', -1), INSTR(v_seed, '\', -1)));
    v_new := REGEXP_REPLACE(v_dir, 'pdbseed', v_name, 1, 1, 'i');
    v_sql := v_sql || ' FILE_NAME_CONVERT = (''' || v_dir || ''', ''' || v_new || ''')';
  END IF;
  DBMS_OUTPUT.PUT_LINE(v_sql);
  EXECUTE IMMEDIATE v_sql;
END;
/

-- 3. Open the PDB and save its state so it opens automatically after a restart.
ALTER PLUGGABLE DATABASE &pdb_name OPEN;
ALTER PLUGGABLE DATABASE &pdb_name SAVE STATE;

-- 4. Quick check (the full verification is in 05_verify.sql).
COLUMN name FORMAT A34
COLUMN con_name FORMAT A34
SELECT con_id, name, open_mode, restricted FROM v$pdbs ORDER BY con_id;
SELECT con_name, state FROM dba_pdb_saved_states WHERE LOWER(con_name) = '&pdb_name';