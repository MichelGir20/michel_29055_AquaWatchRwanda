-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 05_staging_load.sql
-- Purpose     : Task 7 - create the staging table (every column is text) and load the raw file into it
-- Run as      : michel_admin, connected to the PDB wed_29055_michel_aquawatch_db
-- Course      : INSY 8311 Database Development with PL/SQL, Phase IV
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 220
SET PAGESIZE 200
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- Safety check: this script must run as MICHEL_ADMIN inside the project PDB, not in the CDB root.
BEGIN
  IF NOT REGEXP_LIKE(SYS_CONTEXT('USERENV','CON_NAME'), '_29055_michel_aquawatch_db$', 'i')
     OR SYS_CONTEXT('USERENV','SESSION_USER') <> 'MICHEL_ADMIN' THEN
    RAISE_APPLICATION_ERROR(-20100, 'Connect as michel_admin to the PDB wed_29055_michel_aquawatch_db first.');
  END IF;
END;
/

-- Drop the staging table of an earlier run, if any.
BEGIN
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name = 'STG_WFP_RAW') LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' PURGE';
  END LOOP;
END;
/

-- Staging table: one VARCHAR2 column for each of the 39 raw columns, plus the record number.
-- Everything is text, so no row can be rejected because of a bad number or date.
CREATE TABLE stg_wfp_raw (
  src_row VARCHAR2(10),
  instance_id VARCHAR2(200),
  report_date VARCHAR2(200),
  unique_id VARCHAR2(200),
  latitude VARCHAR2(200),
  longitude VARCHAR2(200),
  elevation VARCHAR2(200),
  geo_level_1 VARCHAR2(200),
  geo_level_2 VARCHAR2(200),
  geo_level_3 VARCHAR2(200),
  geo_level_4 VARCHAR2(200),
  geo_level_5 VARCHAR2(200),
  geo_level_6 VARCHAR2(200),
  geo_level_7 VARCHAR2(200),
  level_of_service_score VARCHAR2(200),
  level_of_service VARCHAR2(200),
  has_improved_water_point VARCHAR2(200),
  tech_type_improved VARCHAR2(200),
  tech_type_unimproved VARCHAR2(200),
  functional_over_3_months VARCHAR2(200),
  source_protected VARCHAR2(200),
  num_users VARCHAR2(200),
  users_meets_standard VARCHAR2(200),
  out_of_service_or_broken VARCHAR2(200),
  times_broken_ok VARCHAR2(200),
  days_broken_ok VARCHAR2(200),
  oos_one_day_per_month VARCHAR2(200),
  water_available_on_visit VARCHAR2(200),
  seconds_to_fill_20l VARCHAR2(200),
  piped_or_handpump VARCHAR2(200),
  handpump_flow_rate VARCHAR2(200),
  liters_per_person_per_day VARCHAR2(200),
  quantity_meets_standard VARCHAR2(200),
  test_e_coli VARCHAR2(200),
  test_residual_chlorine VARCHAR2(200),
  test_bacteria VARCHAR2(200),
  other_contaminant_of_concern VARCHAR2(200),
  test_other_contaminant VARCHAR2(200),
  quality_meets_standard VARCHAR2(200),
  good_overall_condition VARCHAR2(200)
) TABLESPACE aquawatch_data;

COMMENT ON TABLE stg_wfp_raw IS 'Working table: the raw WPDx file loaded as text. Not part of the ERD.';

-- ---------------------------------------------------------------------
-- HOW TO LOAD THE FILE (do this now, in a separate window)
--
-- Option A (used here): SQL*Loader. Open a Command Prompt in the repository root and run (one line):
--
--   sqlldr userid=michel_admin/michel@//localhost:1521/wed_29055_michel_aquawatch_db control=database/dml/05_staging_load.ctl log=database/dml/05_staging_load.log
--
--   The control file reads data/processed/wfp_rwanda_staging.csv, a lossless text export of the raw sheet made by
--   data/make_staging_csv.py (nothing is cleaned or converted). The log must say: 2062 Rows successfully loaded.
--
-- Option B: SQL Developer Import Data wizard. Right-click STG_WFP_RAW in the Connections panel, choose Import Data,
--   pick data/processed/wfp_rwanda_staging.csv, tick Header, delimiter comma, enclosure ", import method Insert,
--   map the columns by name (SRC_ROW stays unmapped), keep every column as VARCHAR2, then Finish.
-- ---------------------------------------------------------------------
ACCEPT go CHAR PROMPT 'Load the file now (Option A or B above). When it has finished, press Enter to continue: '

-- Checks after the load.
COLUMN pdb_name FORMAT A34
COLUMN db_user  FORMAT A14
COLUMN run_time FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

SELECT COUNT(*) AS rows_loaded, 2062 AS expected FROM stg_wfp_raw;
SELECT COUNT(*) AS rows_without_instance_id, 1 AS expected FROM stg_wfp_raw WHERE instance_id IS NULL;
SELECT COUNT(*) AS columns_not_text, 0 AS expected FROM user_tab_columns WHERE table_name = 'STG_WFP_RAW' AND data_type <> 'VARCHAR2';
SELECT COUNT(*) AS na_text_cells_in_functional_col, 77 AS expected FROM stg_wfp_raw WHERE functional_over_3_months = 'N/A';
COLUMN unique_id FORMAT A28
COLUMN report_date FORMAT A20
COLUMN geo_level_2 FORMAT A10
COLUMN geo_level_5 FORMAT A14
COLUMN tech_type_improved FORMAT A24
SELECT src_row, unique_id, report_date, latitude, geo_level_2, geo_level_5, tech_type_improved FROM stg_wfp_raw WHERE ROWNUM <= 5;
