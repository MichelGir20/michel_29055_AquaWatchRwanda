-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 06_clean.sql
-- Purpose     : Task 8 - clean the data in a copy of the staging table and record how many rows each step changed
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

ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';   -- the text numbers use a decimal point

-- Working tables of an earlier run are dropped first.
BEGIN
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name IN ('STG_WFP_CLEAN','STG_CLEANING_LOG')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' PURGE';
  END LOOP;
END;
/

-- The raw staging table stays untouched; every step works on this copy.
CREATE TABLE stg_wfp_clean TABLESPACE aquawatch_data AS SELECT * FROM stg_wfp_raw;
COMMENT ON TABLE stg_wfp_clean IS 'Working table: cleaned copy of stg_wfp_raw. Not part of the ERD.';

CREATE TABLE stg_cleaning_log (
  step_no       NUMBER(3),
  step_name     VARCHAR2(200),
  rows_changed  NUMBER(10),
  expected_rows NUMBER(10),
  logged_at     DATE DEFAULT SYSDATE
) TABLESPACE aquawatch_data;
COMMENT ON TABLE stg_cleaning_log IS 'Working table: rows changed by each cleaning step. Not part of the ERD.';

-- Step 1: Remove the placeholder row that has no Instance Id (expected 1)
DECLARE
  n NUMBER;
BEGIN
  DELETE FROM stg_wfp_clean WHERE instance_id IS NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (1, 'Remove the placeholder row that has no Instance Id', n, 1);
  COMMIT;
END;
/

-- Step 2: Trim leading and trailing spaces in all 39 columns (expected 4)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET
    instance_id = TRIM(instance_id),
    report_date = TRIM(report_date),
    unique_id = TRIM(unique_id),
    latitude = TRIM(latitude),
    longitude = TRIM(longitude),
    elevation = TRIM(elevation),
    geo_level_1 = TRIM(geo_level_1),
    geo_level_2 = TRIM(geo_level_2),
    geo_level_3 = TRIM(geo_level_3),
    geo_level_4 = TRIM(geo_level_4),
    geo_level_5 = TRIM(geo_level_5),
    geo_level_6 = TRIM(geo_level_6),
    geo_level_7 = TRIM(geo_level_7),
    level_of_service_score = TRIM(level_of_service_score),
    level_of_service = TRIM(level_of_service),
    has_improved_water_point = TRIM(has_improved_water_point),
    tech_type_improved = TRIM(tech_type_improved),
    tech_type_unimproved = TRIM(tech_type_unimproved),
    functional_over_3_months = TRIM(functional_over_3_months),
    source_protected = TRIM(source_protected),
    num_users = TRIM(num_users),
    users_meets_standard = TRIM(users_meets_standard),
    out_of_service_or_broken = TRIM(out_of_service_or_broken),
    times_broken_ok = TRIM(times_broken_ok),
    days_broken_ok = TRIM(days_broken_ok),
    oos_one_day_per_month = TRIM(oos_one_day_per_month),
    water_available_on_visit = TRIM(water_available_on_visit),
    seconds_to_fill_20l = TRIM(seconds_to_fill_20l),
    piped_or_handpump = TRIM(piped_or_handpump),
    handpump_flow_rate = TRIM(handpump_flow_rate),
    liters_per_person_per_day = TRIM(liters_per_person_per_day),
    quantity_meets_standard = TRIM(quantity_meets_standard),
    test_e_coli = TRIM(test_e_coli),
    test_residual_chlorine = TRIM(test_residual_chlorine),
    test_bacteria = TRIM(test_bacteria),
    other_contaminant_of_concern = TRIM(other_contaminant_of_concern),
    test_other_contaminant = TRIM(test_other_contaminant),
    quality_meets_standard = TRIM(quality_meets_standard),
    good_overall_condition = TRIM(good_overall_condition)
   WHERE instance_id <> TRIM(instance_id)
     OR report_date <> TRIM(report_date)
     OR unique_id <> TRIM(unique_id)
     OR latitude <> TRIM(latitude)
     OR longitude <> TRIM(longitude)
     OR elevation <> TRIM(elevation)
     OR geo_level_1 <> TRIM(geo_level_1)
     OR geo_level_2 <> TRIM(geo_level_2)
     OR geo_level_3 <> TRIM(geo_level_3)
     OR geo_level_4 <> TRIM(geo_level_4)
     OR geo_level_5 <> TRIM(geo_level_5)
     OR geo_level_6 <> TRIM(geo_level_6)
     OR geo_level_7 <> TRIM(geo_level_7)
     OR level_of_service_score <> TRIM(level_of_service_score)
     OR level_of_service <> TRIM(level_of_service)
     OR has_improved_water_point <> TRIM(has_improved_water_point)
     OR tech_type_improved <> TRIM(tech_type_improved)
     OR tech_type_unimproved <> TRIM(tech_type_unimproved)
     OR functional_over_3_months <> TRIM(functional_over_3_months)
     OR source_protected <> TRIM(source_protected)
     OR num_users <> TRIM(num_users)
     OR users_meets_standard <> TRIM(users_meets_standard)
     OR out_of_service_or_broken <> TRIM(out_of_service_or_broken)
     OR times_broken_ok <> TRIM(times_broken_ok)
     OR days_broken_ok <> TRIM(days_broken_ok)
     OR oos_one_day_per_month <> TRIM(oos_one_day_per_month)
     OR water_available_on_visit <> TRIM(water_available_on_visit)
     OR seconds_to_fill_20l <> TRIM(seconds_to_fill_20l)
     OR piped_or_handpump <> TRIM(piped_or_handpump)
     OR handpump_flow_rate <> TRIM(handpump_flow_rate)
     OR liters_per_person_per_day <> TRIM(liters_per_person_per_day)
     OR quantity_meets_standard <> TRIM(quantity_meets_standard)
     OR test_e_coli <> TRIM(test_e_coli)
     OR test_residual_chlorine <> TRIM(test_residual_chlorine)
     OR test_bacteria <> TRIM(test_bacteria)
     OR other_contaminant_of_concern <> TRIM(other_contaminant_of_concern)
     OR test_other_contaminant <> TRIM(test_other_contaminant)
     OR quality_meets_standard <> TRIM(quality_meets_standard)
     OR good_overall_condition <> TRIM(good_overall_condition);
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (2, 'Trim leading and trailing spaces in all 39 columns', n, 4);
  COMMIT;
END;
/

-- Step 3: Turn the placeholder texts No Data and N/A into NULL (expected 794)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET
    instance_id = CASE WHEN instance_id IN ('No Data','N/A') THEN NULL ELSE instance_id END,
    report_date = CASE WHEN report_date IN ('No Data','N/A') THEN NULL ELSE report_date END,
    unique_id = CASE WHEN unique_id IN ('No Data','N/A') THEN NULL ELSE unique_id END,
    latitude = CASE WHEN latitude IN ('No Data','N/A') THEN NULL ELSE latitude END,
    longitude = CASE WHEN longitude IN ('No Data','N/A') THEN NULL ELSE longitude END,
    elevation = CASE WHEN elevation IN ('No Data','N/A') THEN NULL ELSE elevation END,
    geo_level_1 = CASE WHEN geo_level_1 IN ('No Data','N/A') THEN NULL ELSE geo_level_1 END,
    geo_level_2 = CASE WHEN geo_level_2 IN ('No Data','N/A') THEN NULL ELSE geo_level_2 END,
    geo_level_3 = CASE WHEN geo_level_3 IN ('No Data','N/A') THEN NULL ELSE geo_level_3 END,
    geo_level_4 = CASE WHEN geo_level_4 IN ('No Data','N/A') THEN NULL ELSE geo_level_4 END,
    geo_level_5 = CASE WHEN geo_level_5 IN ('No Data','N/A') THEN NULL ELSE geo_level_5 END,
    geo_level_6 = CASE WHEN geo_level_6 IN ('No Data','N/A') THEN NULL ELSE geo_level_6 END,
    geo_level_7 = CASE WHEN geo_level_7 IN ('No Data','N/A') THEN NULL ELSE geo_level_7 END,
    level_of_service_score = CASE WHEN level_of_service_score IN ('No Data','N/A') THEN NULL ELSE level_of_service_score END,
    level_of_service = CASE WHEN level_of_service IN ('No Data','N/A') THEN NULL ELSE level_of_service END,
    has_improved_water_point = CASE WHEN has_improved_water_point IN ('No Data','N/A') THEN NULL ELSE has_improved_water_point END,
    tech_type_improved = CASE WHEN tech_type_improved IN ('No Data','N/A') THEN NULL ELSE tech_type_improved END,
    tech_type_unimproved = CASE WHEN tech_type_unimproved IN ('No Data','N/A') THEN NULL ELSE tech_type_unimproved END,
    functional_over_3_months = CASE WHEN functional_over_3_months IN ('No Data','N/A') THEN NULL ELSE functional_over_3_months END,
    source_protected = CASE WHEN source_protected IN ('No Data','N/A') THEN NULL ELSE source_protected END,
    num_users = CASE WHEN num_users IN ('No Data','N/A') THEN NULL ELSE num_users END,
    users_meets_standard = CASE WHEN users_meets_standard IN ('No Data','N/A') THEN NULL ELSE users_meets_standard END,
    out_of_service_or_broken = CASE WHEN out_of_service_or_broken IN ('No Data','N/A') THEN NULL ELSE out_of_service_or_broken END,
    times_broken_ok = CASE WHEN times_broken_ok IN ('No Data','N/A') THEN NULL ELSE times_broken_ok END,
    days_broken_ok = CASE WHEN days_broken_ok IN ('No Data','N/A') THEN NULL ELSE days_broken_ok END,
    oos_one_day_per_month = CASE WHEN oos_one_day_per_month IN ('No Data','N/A') THEN NULL ELSE oos_one_day_per_month END,
    water_available_on_visit = CASE WHEN water_available_on_visit IN ('No Data','N/A') THEN NULL ELSE water_available_on_visit END,
    seconds_to_fill_20l = CASE WHEN seconds_to_fill_20l IN ('No Data','N/A') THEN NULL ELSE seconds_to_fill_20l END,
    piped_or_handpump = CASE WHEN piped_or_handpump IN ('No Data','N/A') THEN NULL ELSE piped_or_handpump END,
    handpump_flow_rate = CASE WHEN handpump_flow_rate IN ('No Data','N/A') THEN NULL ELSE handpump_flow_rate END,
    liters_per_person_per_day = CASE WHEN liters_per_person_per_day IN ('No Data','N/A') THEN NULL ELSE liters_per_person_per_day END,
    quantity_meets_standard = CASE WHEN quantity_meets_standard IN ('No Data','N/A') THEN NULL ELSE quantity_meets_standard END,
    test_e_coli = CASE WHEN test_e_coli IN ('No Data','N/A') THEN NULL ELSE test_e_coli END,
    test_residual_chlorine = CASE WHEN test_residual_chlorine IN ('No Data','N/A') THEN NULL ELSE test_residual_chlorine END,
    test_bacteria = CASE WHEN test_bacteria IN ('No Data','N/A') THEN NULL ELSE test_bacteria END,
    other_contaminant_of_concern = CASE WHEN other_contaminant_of_concern IN ('No Data','N/A') THEN NULL ELSE other_contaminant_of_concern END,
    test_other_contaminant = CASE WHEN test_other_contaminant IN ('No Data','N/A') THEN NULL ELSE test_other_contaminant END,
    quality_meets_standard = CASE WHEN quality_meets_standard IN ('No Data','N/A') THEN NULL ELSE quality_meets_standard END,
    good_overall_condition = CASE WHEN good_overall_condition IN ('No Data','N/A') THEN NULL ELSE good_overall_condition END
   WHERE instance_id IN ('No Data','N/A')
     OR report_date IN ('No Data','N/A')
     OR unique_id IN ('No Data','N/A')
     OR latitude IN ('No Data','N/A')
     OR longitude IN ('No Data','N/A')
     OR elevation IN ('No Data','N/A')
     OR geo_level_1 IN ('No Data','N/A')
     OR geo_level_2 IN ('No Data','N/A')
     OR geo_level_3 IN ('No Data','N/A')
     OR geo_level_4 IN ('No Data','N/A')
     OR geo_level_5 IN ('No Data','N/A')
     OR geo_level_6 IN ('No Data','N/A')
     OR geo_level_7 IN ('No Data','N/A')
     OR level_of_service_score IN ('No Data','N/A')
     OR level_of_service IN ('No Data','N/A')
     OR has_improved_water_point IN ('No Data','N/A')
     OR tech_type_improved IN ('No Data','N/A')
     OR tech_type_unimproved IN ('No Data','N/A')
     OR functional_over_3_months IN ('No Data','N/A')
     OR source_protected IN ('No Data','N/A')
     OR num_users IN ('No Data','N/A')
     OR users_meets_standard IN ('No Data','N/A')
     OR out_of_service_or_broken IN ('No Data','N/A')
     OR times_broken_ok IN ('No Data','N/A')
     OR days_broken_ok IN ('No Data','N/A')
     OR oos_one_day_per_month IN ('No Data','N/A')
     OR water_available_on_visit IN ('No Data','N/A')
     OR seconds_to_fill_20l IN ('No Data','N/A')
     OR piped_or_handpump IN ('No Data','N/A')
     OR handpump_flow_rate IN ('No Data','N/A')
     OR liters_per_person_per_day IN ('No Data','N/A')
     OR quantity_meets_standard IN ('No Data','N/A')
     OR test_e_coli IN ('No Data','N/A')
     OR test_residual_chlorine IN ('No Data','N/A')
     OR test_bacteria IN ('No Data','N/A')
     OR other_contaminant_of_concern IN ('No Data','N/A')
     OR test_other_contaminant IN ('No Data','N/A')
     OR quality_meets_standard IN ('No Data','N/A')
     OR good_overall_condition IN ('No Data','N/A');
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (3, 'Turn the placeholder texts No Data and N/A into NULL', n, 794);
  COMMIT;
END;
/

-- Step 4: Merge spelling variants of village names (gatete to Gatete, mahoro to Mahoro) (expected 6)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET geo_level_5 = CASE geo_level_5 WHEN 'gatete' THEN 'Gatete' WHEN 'mahoro' THEN 'Mahoro' END
   WHERE geo_level_5 IN ('gatete','mahoro');
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (4, 'Merge spelling variants of village names (gatete to Gatete, mahoro to Mahoro)', n, 6);
  COMMIT;
END;
/

-- Step 5: Merge the spelling variant yes into Yes in the contaminant column (expected 1)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET other_contaminant_of_concern = 'Yes' WHERE other_contaminant_of_concern = 'yes';
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (5, 'Merge the spelling variant yes into Yes in the contaminant column', n, 1);
  COMMIT;
END;
/

-- Step 6: Resolve the row that has both an improved and an unimproved technology (keep the improved one) (expected 1)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET tech_type_unimproved = NULL
   WHERE tech_type_improved IS NOT NULL AND tech_type_unimproved IS NOT NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (6, 'Resolve the row that has both an improved and an unimproved technology (keep the improved one)', n, 1);
  COMMIT;
END;
/

-- Step 7: Replace the first-name prefix joelsurvey in the keys with kicukirosurvey (expected 131)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET
    unique_id   = REPLACE(unique_id,   'joelsurvey-', 'kicukirosurvey-'),
    instance_id = REPLACE(instance_id, 'joelsurvey-', 'kicukirosurvey-')
   WHERE unique_id LIKE 'joelsurvey-%';
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (7, 'Replace the first-name prefix joelsurvey in the keys with kicukirosurvey', n, 131);
  COMMIT;
END;
/

-- Step 8: Remove duplicate rows (same unique_id, keep the first) (expected 0)
DECLARE
  n NUMBER;
BEGIN
  DELETE FROM stg_wfp_clean a
   WHERE a.rowid > (SELECT MIN(b.rowid) FROM stg_wfp_clean b WHERE b.unique_id = a.unique_id);
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (8, 'Remove duplicate rows (same unique_id, keep the first)', n, 0);
  COMMIT;
END;
/

-- Step 9: Convert the 15 flag columns: 1 to Y, 0 to N, Yes to Y (expected 2057)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET
    functional_over_3_months = CASE functional_over_3_months WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE functional_over_3_months END,
    source_protected = CASE source_protected WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE source_protected END,
    users_meets_standard = CASE users_meets_standard WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE users_meets_standard END,
    out_of_service_or_broken = CASE out_of_service_or_broken WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE out_of_service_or_broken END,
    times_broken_ok = CASE times_broken_ok WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE times_broken_ok END,
    days_broken_ok = CASE days_broken_ok WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE days_broken_ok END,
    oos_one_day_per_month = CASE oos_one_day_per_month WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE oos_one_day_per_month END,
    water_available_on_visit = CASE water_available_on_visit WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE water_available_on_visit END,
    quantity_meets_standard = CASE quantity_meets_standard WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE quantity_meets_standard END,
    test_e_coli = CASE test_e_coli WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE test_e_coli END,
    test_residual_chlorine = CASE test_residual_chlorine WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE test_residual_chlorine END,
    test_bacteria = CASE test_bacteria WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE test_bacteria END,
    test_other_contaminant = CASE test_other_contaminant WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE test_other_contaminant END,
    quality_meets_standard = CASE quality_meets_standard WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE quality_meets_standard END,
    good_overall_condition = CASE good_overall_condition WHEN '1' THEN 'Y' WHEN '0' THEN 'N' WHEN 'Yes' THEN 'Y' ELSE good_overall_condition END
   WHERE functional_over_3_months IS NOT NULL
      OR source_protected IS NOT NULL
      OR users_meets_standard IS NOT NULL
      OR out_of_service_or_broken IS NOT NULL
      OR times_broken_ok IS NOT NULL
      OR days_broken_ok IS NOT NULL
      OR oos_one_day_per_month IS NOT NULL
      OR water_available_on_visit IS NOT NULL
      OR quantity_meets_standard IS NOT NULL
      OR test_e_coli IS NOT NULL
      OR test_residual_chlorine IS NOT NULL
      OR test_bacteria IS NOT NULL
      OR test_other_contaminant IS NOT NULL
      OR quality_meets_standard IS NOT NULL
      OR good_overall_condition IS NOT NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (9, 'Convert the 15 flag columns: 1 to Y, 0 to N, Yes to Y', n, 2057);
  COMMIT;
END;
/

-- Steps 10 to 17: type conversion. Typed columns are added to the cleaned copy and filled from the text columns.
ALTER TABLE stg_wfp_clean ADD (report_dt DATE, lat_n NUMBER, lon_n NUMBER, elev_n NUMBER, users_n NUMBER, secs_n NUMBER, lpcd_n NUMBER, score_n NUMBER);

-- Step 10: Convert the Excel serial number in report_date to a DATE (expected 2061)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET report_dt = DATE '1899-12-30' + ROUND(TO_NUMBER(report_date) * 86400) / 86400 WHERE report_date IS NOT NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (10, 'Convert the Excel serial number in report_date to a DATE', n, 2061);
  COMMIT;
END;
/

-- Step 11: Convert latitude to a number (expected 2061)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET lat_n = TO_NUMBER(latitude) WHERE latitude IS NOT NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (11, 'Convert latitude to a number', n, 2061);
  COMMIT;
END;
/

-- Step 12: Convert longitude to a number (expected 2061)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET lon_n = TO_NUMBER(longitude) WHERE longitude IS NOT NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (12, 'Convert longitude to a number', n, 2061);
  COMMIT;
END;
/

-- Step 13: Convert elevation to a number (expected 2047)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET elev_n = TO_NUMBER(elevation) WHERE elevation IS NOT NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (13, 'Convert elevation to a number', n, 2047);
  COMMIT;
END;
/

-- Step 14: Convert num_users to a number (expected 2061)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET users_n = TO_NUMBER(num_users) WHERE num_users IS NOT NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (14, 'Convert num_users to a number', n, 2061);
  COMMIT;
END;
/

-- Step 15: Convert seconds_to_fill_20l to a number (expected 1653)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET secs_n = TO_NUMBER(seconds_to_fill_20l) WHERE seconds_to_fill_20l IS NOT NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (15, 'Convert seconds_to_fill_20l to a number', n, 1653);
  COMMIT;
END;
/

-- Step 16: Convert liters_per_person_per_day to a number (expected 1281)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET lpcd_n = TO_NUMBER(liters_per_person_per_day) WHERE liters_per_person_per_day IS NOT NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (16, 'Convert liters_per_person_per_day to a number', n, 1281);
  COMMIT;
END;
/

-- Step 17: Convert the source service score to a number (kept to check the calculated score) (expected 2061)
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_wfp_clean SET score_n = TO_NUMBER(level_of_service_score) WHERE level_of_service_score IS NOT NULL;
  n := SQL%ROWCOUNT;
  INSERT INTO stg_cleaning_log (step_no, step_name, rows_changed, expected_rows) VALUES (17, 'Convert the source service score to a number (kept to check the calculated score)', n, 2061);
  COMMIT;
END;
/

-- Result of every step. Every line must say OK.
COLUMN pdb_name FORMAT A34
COLUMN db_user  FORMAT A14
COLUMN run_time FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

COLUMN step_name FORMAT A92
SELECT step_no, step_name, rows_changed, expected_rows, CASE WHEN rows_changed = expected_rows THEN 'OK' ELSE 'CHECK' END AS result
  FROM stg_cleaning_log ORDER BY step_no;
SELECT (SELECT COUNT(*) FROM stg_wfp_raw) AS rows_in_raw_staging, (SELECT COUNT(*) FROM stg_wfp_clean) AS rows_in_clean_copy,
       (SELECT COUNT(DISTINCT unique_id) FROM stg_wfp_clean) AS distinct_unique_ids FROM dual;
