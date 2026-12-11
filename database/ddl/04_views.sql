-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : 04_views.sql
-- Purpose     : Task 6 - create the views (reporting, summary and protected views)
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

-- 1. REPORTING VIEW: one readable row per water point, joining 7 tables.
--    Shows the district-to-village location, the technology, the latest survey visit, and the service score and level.
--    The score is the sum of eight 1/0 values (see data_dictionary.md, section 5); a PL/SQL function replaces this in Phase V.
CREATE OR REPLACE VIEW vw_water_point_overview AS
SELECT x.*,
       CASE WHEN x.service_score = 0 THEN 'No Improved System'
            WHEN x.service_score <= 2 THEN 'Inadequate'
            WHEN x.service_score <= 5 THEN 'Basic'
            WHEN x.service_score <= 7 THEN 'Intermediate'
            ELSE 'High' END AS service_level
  FROM (SELECT wp.water_point_id, d.district_name, s.sector_name, c.cell_name, v.village_name,
               t.technology_name, t.is_improved, wp.supply_type, wp.latitude, wp.longitude,
               wp.current_status, wp.is_active, lo.observation_date, lo.users_served, lo.good_overall_condition,
               ( CASE WHEN t.is_improved = 'Y' THEN 1 ELSE 0 END
             + CASE WHEN lo.source_protected = 'Y' THEN 1 ELSE 0 END
             + CASE WHEN lo.meets_users_standard = 'Y' THEN 1 ELSE 0 END
             + CASE WHEN lo.out_of_service_one_day_or_less_per_month = 'Y' THEN 1 ELSE 0 END
             + CASE WHEN lo.water_available_on_visit = 'Y' THEN 1 ELSE 0 END
             + CASE WHEN lo.meets_quantity_standard = 'Y' THEN 1 ELSE 0 END
             + CASE WHEN lo.meets_quality_standard = 'Y' THEN 1 ELSE 0 END
             + CASE WHEN lo.good_overall_condition = 'Y' THEN 1 ELSE 0 END ) AS service_score
          FROM water_points wp
          JOIN villages     v ON v.village_id = wp.village_id
          JOIN cells        c ON c.cell_id = v.cell_id
          JOIN sectors      s ON s.sector_id = c.sector_id
          JOIN districts    d ON d.district_id = s.district_id
          JOIN technologies t ON t.technology_id = wp.technology_id
          LEFT JOIN (SELECT o.*, ROW_NUMBER() OVER (PARTITION BY o.water_point_id ORDER BY o.observation_date DESC, o.observation_id DESC) AS rn
                       FROM survey_observations o) lo
                 ON lo.water_point_id = wp.water_point_id AND lo.rn = 1) x;

-- 2. SUMMARY VIEW (GROUP BY): totals per district for the manager and the dashboard.
CREATE OR REPLACE VIEW vw_district_summary AS
SELECT district_name,
       COUNT(*)                                                   AS water_points,
       SUM(CASE WHEN is_improved = 'Y' THEN 1 ELSE 0 END)         AS improved_water_points,
       ROUND(100 * SUM(CASE WHEN is_improved = 'Y' THEN 1 ELSE 0 END) / COUNT(*), 1) AS improved_pct,
       SUM(users_served)                                          AS people_served,
       ROUND(AVG(users_served), 1)                                AS avg_users_per_point,
       SUM(CASE WHEN current_status = 'Functional' THEN 1 ELSE 0 END)        AS functional_points,
       SUM(CASE WHEN current_status = 'Needs maintenance' THEN 1 ELSE 0 END) AS needs_maintenance,
       SUM(CASE WHEN current_status = 'Unknown' THEN 1 ELSE 0 END)           AS status_unknown
  FROM vw_water_point_overview
 GROUP BY district_name;

-- 3. SUMMARY VIEW (GROUP BY on two columns): water points and people served per district and service level.
CREATE OR REPLACE VIEW vw_service_level_summary AS
SELECT district_name, service_level, COUNT(*) AS water_points, SUM(users_served) AS people_served
  FROM vw_water_point_overview
 GROUP BY district_name, service_level;

-- 4. REPORTING AND SUMMARY VIEW: water-quality results per district and test, joining 8 tables.
CREATE OR REPLACE VIEW vw_water_quality_summary AS
SELECT d.district_name, t.test_name,
       COUNT(*) AS results,
       SUM(CASE WHEN r.meets_standard = 'Y' THEN 1 ELSE 0 END) AS met_standard,
       ROUND(100 * SUM(CASE WHEN r.meets_standard = 'Y' THEN 1 ELSE 0 END) / COUNT(*), 1) AS met_pct
  FROM water_quality_results r
  JOIN water_quality_tests t  ON t.test_id = r.test_id
  JOIN survey_observations o  ON o.observation_id = r.observation_id
  JOIN water_points wp        ON wp.water_point_id = o.water_point_id
  JOIN villages v             ON v.village_id = wp.village_id
  JOIN cells c                ON c.cell_id = v.cell_id
  JOIN sectors s              ON s.sector_id = c.sector_id
  JOIN districts d            ON d.district_id = s.district_id
 GROUP BY d.district_name, t.test_name;

-- 5. PROTECTED VIEW, WITH READ ONLY: the map layer for the Streamlit dashboard.
--    WITH READ ONLY was chosen because the dashboard only shows data; every change must go through the PL/SQL procedures
--    that enforce the business rules, so no INSERT, UPDATE or DELETE is allowed through this view.
CREATE OR REPLACE VIEW vw_water_points_map AS
SELECT water_point_id, district_name, village_name, technology_name, latitude, longitude, current_status, service_level, users_served
  FROM vw_water_point_overview
 WHERE is_active = 'Y'
WITH READ ONLY;

-- 6. PROTECTED VIEW, WITH CHECK OPTION: the coordinator's list of fault reports that are not closed.
--    WITH CHECK OPTION was chosen because this view may be used to correct a report (for example its priority), but an
--    update must never move a row out of the view, for instance by closing it; closing goes through the proper procedure.
CREATE OR REPLACE VIEW vw_open_fault_reports AS
SELECT fault_report_id, water_point_id, registered_by, reported_date, description, reporter_role, priority_class, status
  FROM fault_reports
 WHERE status IN ('Open', 'Awaiting assignment', 'In progress')
WITH CHECK OPTION CONSTRAINT ck_vw_open_fault_reports;

COLUMN pdb_name FORMAT A34
COLUMN db_user  FORMAT A14
COLUMN run_time FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

COLUMN view_name FORMAT A30
SELECT view_name, read_only FROM user_views WHERE view_name LIKE 'VW\_%' ESCAPE '\' ORDER BY view_name;
