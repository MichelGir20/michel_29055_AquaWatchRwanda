-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
-- Business question: Which water points have the strongest/weakest service
-- indicator scores within each district? RANK preserves ties.
SELECT district_name, water_point_id, service_score,
       RANK() OVER (PARTITION BY district_name ORDER BY service_score DESC) AS score_rank
FROM vw_water_point_overview
ORDER BY district_name, score_rank, water_point_id;
