-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : wed (Wednesday)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and
--               Maintenance Prioritization System
-- Script      : test_queries.sql
-- Purpose     : Task 10 - test queries: joins, GROUP BY and subqueries
-- Run as      : michel_admin, connected to the PDB wed_29055_michel_aquawatch_db (after 07_load_tables.sql)
-- Course      : INSY 8311 Database Development with PL/SQL, Phase IV
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 220
SET PAGESIZE 200
WHENEVER SQLERROR CONTINUE

-- Safety check: this script must run as MICHEL_ADMIN inside the project PDB, not in the CDB root.
BEGIN
  IF NOT REGEXP_LIKE(SYS_CONTEXT('USERENV','CON_NAME'), '_29055_michel_aquawatch_db$', 'i')
     OR SYS_CONTEXT('USERENV','SESSION_USER') <> 'MICHEL_ADMIN' THEN
    RAISE_APPLICATION_ERROR(-20100, 'Connect as michel_admin to the PDB wed_29055_michel_aquawatch_db first.');
  END IF;
END;
/

COLUMN pdb_name FORMAT A34
COLUMN db_user  FORMAT A14
COLUMN run_time FORMAT A20
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT === JOINS ===
PROMPT Q1 (INNER JOIN of 6 tables): each water point with its full location and technology
COLUMN water_point_id FORMAT A28
COLUMN technology_name FORMAT A34
SELECT wp.water_point_id, d.district_name, s.sector_name, c.cell_name, v.village_name, t.technology_name
  FROM water_points wp
  JOIN villages v ON v.village_id = wp.village_id
  JOIN cells c ON c.cell_id = v.cell_id
  JOIN sectors s ON s.sector_id = c.sector_id
  JOIN districts d ON d.district_id = s.district_id
  JOIN technologies t ON t.technology_id = wp.technology_id
 ORDER BY wp.water_point_id FETCH FIRST 10 ROWS ONLY;

PROMPT Q2 (LEFT JOIN): the villages with the most water points, and whether any village has none
SELECT v.village_name, c.cell_name, COUNT(wp.water_point_id) AS water_points
  FROM villages v JOIN cells c ON c.cell_id = v.cell_id
  LEFT JOIN water_points wp ON wp.village_id = v.village_id
 GROUP BY v.village_id, v.village_name, c.cell_name
 ORDER BY water_points DESC, v.village_name FETCH FIRST 10 ROWS ONLY;

PROMPT Q3 (JOIN through the junction table): water quality results with the test name and the visit date
SELECT o.water_point_id, TO_CHAR(o.observation_date,'YYYY-MM-DD') AS visit_date, t.test_name, r.meets_standard
  FROM water_quality_results r
  JOIN water_quality_tests t ON t.test_id = r.test_id
  JOIN survey_observations o ON o.observation_id = r.observation_id
 ORDER BY o.water_point_id, t.test_id FETCH FIRST 12 ROWS ONLY;

PROMPT === GROUP BY ===
PROMPT Q4: water points and people served per district
SELECT d.district_name, COUNT(*) AS water_points, SUM(o.users_served) AS people_served, ROUND(AVG(o.users_served),1) AS avg_users
  FROM water_points wp
  JOIN survey_observations o ON o.water_point_id = wp.water_point_id
  JOIN villages v ON v.village_id = wp.village_id JOIN cells c ON c.cell_id = v.cell_id
  JOIN sectors s ON s.sector_id = c.sector_id JOIN districts d ON d.district_id = s.district_id
 GROUP BY d.district_name ORDER BY d.district_name;

PROMPT Q5 (GROUP BY with HAVING): technologies used by more than 20 water points
SELECT t.technology_name, t.is_improved, COUNT(*) AS water_points
  FROM water_points wp JOIN technologies t ON t.technology_id = wp.technology_id
 GROUP BY t.technology_name, t.is_improved HAVING COUNT(*) > 20 ORDER BY water_points DESC;

PROMPT Q6 (GROUP BY on a date): survey visits per month
SELECT TO_CHAR(observation_date,'YYYY-MM') AS month, COUNT(*) AS visits FROM survey_observations GROUP BY TO_CHAR(observation_date,'YYYY-MM') ORDER BY 1;

PROMPT === SUBQUERIES ===
PROMPT Q7 (scalar subquery): the 10 water points that serve more people than the average
SELECT water_point_id, users_served FROM survey_observations
 WHERE users_served > (SELECT AVG(users_served) FROM survey_observations)
 ORDER BY users_served DESC FETCH FIRST 10 ROWS ONLY;

PROMPT Q8 (subquery in HAVING): districts with more water points than the average district
SELECT district_name, COUNT(*) AS water_points FROM vw_water_point_overview GROUP BY district_name
HAVING COUNT(*) > (SELECT AVG(cnt) FROM (SELECT COUNT(*) AS cnt FROM vw_water_point_overview GROUP BY district_name));

PROMPT Q9 (IN subquery): water points in villages that have more than 10 water points
SELECT COUNT(*) AS water_points FROM water_points
 WHERE village_id IN (SELECT village_id FROM water_points GROUP BY village_id HAVING COUNT(*) > 10);

PROMPT Q10 (NOT EXISTS): water points with no water-quality result
SELECT COUNT(*) AS water_points_without_results FROM water_points wp
 WHERE NOT EXISTS (SELECT 1 FROM survey_observations o JOIN water_quality_results r ON r.observation_id = o.observation_id
                    WHERE o.water_point_id = wp.water_point_id);

PROMPT Q11 (correlated subquery): water points whose users are above the average of their own technology
SELECT wp.water_point_id, t.technology_name, o.users_served
  FROM water_points wp JOIN technologies t ON t.technology_id = wp.technology_id JOIN survey_observations o ON o.water_point_id = wp.water_point_id
 WHERE o.users_served > (SELECT AVG(o2.users_served) FROM survey_observations o2 JOIN water_points w2 ON w2.water_point_id = o2.water_point_id WHERE w2.technology_id = wp.technology_id)
 ORDER BY o.users_served DESC FETCH FIRST 10 ROWS ONLY;
