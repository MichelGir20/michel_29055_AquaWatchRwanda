-- Name: Michel Girinshuti | Student ID: 29055 | Group: wed (Wednesday) | Project: AquaWatch Rwanda
-- SQL*Loader control file for Phase IV, task 7. Run from the repository root (see 05_staging_load.sql).
OPTIONS (SKIP=1, ERRORS=0)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/processed/wfp_rwanda_staging.csv'
BADFILE 'database/dml/05_staging_load.bad'
DISCARDFILE 'database/dml/05_staging_load.dsc'
TRUNCATE
INTO TABLE stg_wfp_raw
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  src_row RECNUM,
  instance_id,
  report_date,
  unique_id,
  latitude,
  longitude,
  elevation,
  geo_level_1,
  geo_level_2,
  geo_level_3,
  geo_level_4,
  geo_level_5,
  geo_level_6,
  geo_level_7,
  level_of_service_score,
  level_of_service,
  has_improved_water_point,
  tech_type_improved,
  tech_type_unimproved,
  functional_over_3_months,
  source_protected,
  num_users,
  users_meets_standard,
  out_of_service_or_broken,
  times_broken_ok,
  days_broken_ok,
  oos_one_day_per_month,
  water_available_on_visit,
  seconds_to_fill_20l,
  piped_or_handpump,
  handpump_flow_rate,
  liters_per_person_per_day,
  quantity_meets_standard,
  test_e_coli,
  test_residual_chlorine,
  test_bacteria,
  other_contaminant_of_concern,
  test_other_contaminant,
  quality_meets_standard,
  good_overall_condition
)
