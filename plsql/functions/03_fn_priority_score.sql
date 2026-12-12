-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (as recorded in Phase IV scripts)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and Maintenance Prioritization System
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_priority_score(
  p_water_point_id IN water_points.water_point_id%TYPE
) RETURN NUMBER IS
BEGIN
  RETURN pkg_aquawatch.fn_priority_score(p_water_point_id);
EXCEPTION WHEN OTHERS THEN RAISE;
END fn_priority_score;
/
SHOW ERRORS FUNCTION fn_priority_score
