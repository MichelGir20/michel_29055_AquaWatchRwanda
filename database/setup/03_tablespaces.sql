-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : GROUP_NAME   (replace with your group name)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 03_tablespaces.sql
-- Purpose     : Task 3 - create the data, index and temporary tablespaces and set the admin user defaults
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

ALTER SESSION SET CONTAINER = &pdb_name;

DECLARE
  v_oft VARCHAR2(512);
  v_sys VARCHAR2(1024);
  v_dir VARCHAR2(1024);
  FUNCTION file_spec(p_file VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    IF v_oft IS NOT NULL THEN RETURN ''; END IF;      -- Oracle Managed Files: Oracle chooses the file name
    RETURN '''' || v_dir || p_file || '''';
  END;
  FUNCTION ts_exists(p_name VARCHAR2) RETURN BOOLEAN IS
    v_n NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_n FROM dba_tablespaces WHERE tablespace_name = UPPER(p_name);
    RETURN v_n > 0;
  END;
  PROCEDURE run(p_sql VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(p_sql);
    EXECUTE IMMEDIATE p_sql;
  END;
BEGIN
  SELECT value INTO v_oft FROM v$parameter WHERE name = 'db_create_file_dest';
  SELECT name INTO v_sys FROM v$datafile WHERE REGEXP_LIKE(name, 'system[^/\\]*$', 'i') AND ROWNUM = 1;
  v_dir := SUBSTR(v_sys, 1, GREATEST(INSTR(v_sys, '/', -1), INSTR(v_sys, '\', -1)));

  IF NOT ts_exists('aquawatch_data') THEN
    run('CREATE TABLESPACE aquawatch_data DATAFILE ' || file_spec('aquawatch_data01.dbf') || ' SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G');
  END IF;
  IF NOT ts_exists('aquawatch_idx') THEN
    run('CREATE TABLESPACE aquawatch_idx DATAFILE ' || file_spec('aquawatch_idx01.dbf') || ' SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M');
  END IF;
  IF NOT ts_exists('aquawatch_temp') THEN
    run('CREATE TEMPORARY TABLESPACE aquawatch_temp TEMPFILE ' || file_spec('aquawatch_temp01.dbf') || ' SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M');
  END IF;
END;
/

-- Defaults and quotas for the admin user.
ALTER USER michel_admin
  DEFAULT TABLESPACE aquawatch_data
  TEMPORARY TABLESPACE aquawatch_temp
  QUOTA UNLIMITED ON aquawatch_data
  QUOTA UNLIMITED ON aquawatch_idx;

COLUMN pdb_name   FORMAT A34
COLUMN db_user    FORMAT A18
COLUMN run_time   FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
COLUMN tablespace_name FORMAT A18
SELECT tablespace_name, contents, status FROM dba_tablespaces WHERE tablespace_name LIKE 'AQUAWATCH%' ORDER BY tablespace_name;
