-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (as recorded in Phase IV scripts)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and Maintenance Prioritization System
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_functionality_rate(
  p_district_name IN districts.district_name%TYPE
) RETURN NUMBER IS
BEGIN
  RETURN pkg_aquawatch.fn_functionality_rate(p_district_name);
EXCEPTION WHEN OTHERS THEN RAISE;
END fn_functionality_rate;
/
SHOW ERRORS FUNCTION fn_functionality_rate
