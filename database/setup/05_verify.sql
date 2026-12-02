-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : GROUP_NAME   (replace with your group name)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 05_verify.sql
-- Purpose     : Task 6 - verification queries (and the HTTPS port for Task 5)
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
COLUMN pdb_name   FORMAT A34
COLUMN db_user    FORMAT A18
COLUMN run_time   FORMAT A20
COLUMN name FORMAT A34
COLUMN con_name FORMAT A34
COLUMN tablespace_name FORMAT A18
COLUMN file_name FORMAT A60
COLUMN username FORMAT A16
COLUMN default_tablespace FORMAT A20
COLUMN temporary_tablespace FORMAT A20

PROMPT === 1. The PDB exists and is open (CDB root view) ===
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
SELECT con_id, name, open_mode, restricted FROM v$pdbs WHERE LOWER(name) = '&pdb_name';
SELECT con_name, state FROM dba_pdb_saved_states WHERE LOWER(con_name) = '&pdb_name';

PROMPT === 2. Archive log mode of the database (CDB level) ===
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
SELECT name, log_mode FROM v$database;

PROMPT === 3. Task 5: HTTPS port 5555 (55 + last two digits of ID 29055), set inside the PDB ===
PROMPT EM Express is desupported in Oracle AI Database 26ai, so the port is set as asked but the tool itself is not available.
PROMPT Use the SQL Developer DBA panel for the Task 5 screenshots.
ALTER SESSION SET CONTAINER = &pdb_name;
BEGIN
  DBMS_XDB_CONFIG.SETHTTPSPORT(5555);
  DBMS_OUTPUT.PUT_LINE('HTTPS port set to 5555');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Could not set the HTTPS port: ' || SQLERRM);
END;
/
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT AS https_port FROM dual;

PROMPT === 4. Log in as the admin user inside the PDB ===
CONNECT michel_admin/michel@//&db_host/&pdb_name
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT === 5. The PDB is open (PDB view) ===
SELECT con_id, name, open_mode FROM v$pdbs;

PROMPT === 6. Default and temporary tablespace of the admin user ===
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
SELECT username, default_tablespace, temporary_tablespace FROM dba_users WHERE username = 'MICHEL_ADMIN';
SELECT tablespace_name, CASE WHEN max_bytes = -1 THEN 'UNLIMITED' ELSE TO_CHAR(max_bytes) END AS quota
  FROM dba_ts_quotas WHERE username = 'MICHEL_ADMIN' ORDER BY tablespace_name;

PROMPT === 7. Each tablespace: size, autoextend, increment and maximum size ===
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
COLUMN size_mb FORMAT 999999
COLUMN next_mb FORMAT 999999
COLUMN max_mb  FORMAT 999999
SELECT f.tablespace_name, 'DATAFILE' AS file_type, f.file_name,
       ROUND(f.bytes/1024/1024) AS size_mb, f.autoextensible,
       ROUND(f.increment_by * p.block_size/1024/1024) AS next_mb, ROUND(f.maxbytes/1024/1024) AS max_mb
  FROM dba_data_files f, (SELECT TO_NUMBER(value) AS block_size FROM v$parameter WHERE name = 'db_block_size') p
 WHERE f.tablespace_name LIKE 'AQUAWATCH%'
UNION ALL
SELECT t.tablespace_name, 'TEMPFILE', t.file_name,
       ROUND(t.bytes/1024/1024), t.autoextensible,
       ROUND(t.increment_by * p.block_size/1024/1024), ROUND(t.maxbytes/1024/1024)
  FROM dba_temp_files t, (SELECT TO_NUMBER(value) AS block_size FROM v$parameter WHERE name = 'db_block_size') p
 WHERE t.tablespace_name LIKE 'AQUAWATCH%'
 ORDER BY 1;
