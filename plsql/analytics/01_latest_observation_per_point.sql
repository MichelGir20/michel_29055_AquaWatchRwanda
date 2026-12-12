-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
-- Business question: What is the latest survey condition for every water point?
-- ROW_NUMBER selects one most-recent visit per point (ties broken by observation_id).
SELECT water_point_id, observation_date, good_overall_condition,
       water_available_on_visit, users_served
FROM (
  SELECT so.water_point_id, so.observation_date, so.good_overall_condition,
         so.water_available_on_visit, so.users_served,
         ROW_NUMBER() OVER (
           PARTITION BY so.water_point_id
           ORDER BY so.observation_date DESC, so.observation_id DESC
         ) AS rn
  FROM survey_observations so
)
WHERE rn = 1
ORDER BY water_point_id;
