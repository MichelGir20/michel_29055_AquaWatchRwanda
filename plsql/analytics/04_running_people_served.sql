-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
-- Business question: How does cumulative reported population served build
-- as we move through water points, district by district?
SELECT district_name, water_point_id, users_served,
       SUM(users_served) OVER (
         PARTITION BY district_name
         ORDER BY water_point_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS district_running_people_served
FROM vw_water_point_overview
ORDER BY district_name, water_point_id;
