-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (as recorded in Phase IV scripts)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and Maintenance Prioritization System
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_open_work_order_count(
  p_technician_id IN technicians.technician_id%TYPE
) RETURN NUMBER IS
BEGIN
  RETURN pkg_aquawatch.fn_open_work_order_count(p_technician_id);
EXCEPTION WHEN OTHERS THEN RAISE;
END fn_open_work_order_count;
/
SHOW ERRORS FUNCTION fn_open_work_order_count
