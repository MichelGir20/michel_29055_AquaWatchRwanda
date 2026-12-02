-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : GROUP_NAME   (replace with your group name)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 04_archive_log.sql
-- Purpose     : Task 4 - show the archive log mode and, on a LOCAL installation only, enable ARCHIVELOG
-- Run as      : SQL*Plus on the database server: set ORACLE_SID=FREE, then  sqlplus sys as sysdba  (not through the listener; the restart needs a local connection)
-- Course      : INSY 8311 Database Development with PL/SQL, Phase III
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT === Task 4: archive log mode (CDB level) ===
COLUMN pdb_name   FORMAT A34
COLUMN db_user    FORMAT A18
COLUMN run_time   FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
COLUMN name FORMAT A12
SELECT name, log_mode, cdb FROM v$database;
ARCHIVE LOG LIST

-- WHY ARCHIVE LOGGING CANNOT BE ENABLED FOR A SINGLE PDB
-- Archiving copies filled online redo log files, and a container database has ONE set of redo logs and
-- ONE control file that every PDB shares, so a PDB has no redo log of its own to archive. The mode
-- (ARCHIVELOG or NOARCHIVELOG) is stored in that control file and can only be changed while the CDB is
-- mounted but not open. It therefore applies to the whole CDB and needs a restart of the whole instance.

-- ---------------------------------------------------------------------
-- LOCAL INSTALLATION ONLY. Do NOT run these steps on the shared lab server.
-- They restart the whole CDB.
-- ---------------------------------------------------------------------
PROMPT
PROMPT *** LOCAL INSTALLATION ONLY: the next steps restart the whole CDB. ***
PROMPT *** If you type anything except YES, the script stops at the next statement. That is intended. ***
ACCEPT answer CHAR PROMPT 'Type YES to enable ARCHIVELOG on this local installation: '
WHENEVER SQLERROR EXIT FAILURE
SELECT 1/DECODE(UPPER('&answer'),'YES',1,0) AS you_did_not_type_yes_stopping FROM dual;
SELECT 1/DECODE(log_mode,'NOARCHIVELOG',1,0) AS archivelog_already_on_stopping FROM v$database;

SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ALTER PLUGGABLE DATABASE ALL OPEN;

PROMPT === After the change ===
ARCHIVE LOG LIST
SELECT name, log_mode FROM v$database;
COLUMN name FORMAT A34
SELECT con_id, name, open_mode FROM v$pdbs ORDER BY con_id;
