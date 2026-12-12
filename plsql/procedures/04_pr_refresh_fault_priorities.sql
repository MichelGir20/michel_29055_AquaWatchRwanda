-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (as recorded in Phase IV scripts)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and Maintenance Prioritization System
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
CREATE OR REPLACE PROCEDURE pr_refresh_fault_priorities(
  p_rows_updated OUT NUMBER
) IS
BEGIN
  pkg_aquawatch.pr_refresh_fault_priorities(p_rows_updated);
EXCEPTION WHEN OTHERS THEN RAISE;
END pr_refresh_fault_priorities;
/
SHOW ERRORS PROCEDURE pr_refresh_fault_priorities
