-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (as recorded in Phase IV scripts)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and Maintenance Prioritization System
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
CREATE OR REPLACE PROCEDURE pr_record_maintenance(
  p_work_order_id IN work_orders.work_order_id%TYPE,
  p_work_performed IN maintenance_records.work_performed%TYPE,
  p_parts_used IN maintenance_records.parts_used%TYPE,
  p_reported_outcome IN maintenance_records.reported_outcome%TYPE,
  p_maintenance_id OUT maintenance_records.maintenance_id%TYPE
) IS
BEGIN
  pkg_aquawatch.pr_record_maintenance(p_work_order_id,p_work_performed,p_parts_used,
    p_reported_outcome,p_maintenance_id);
EXCEPTION WHEN OTHERS THEN RAISE;
END pr_record_maintenance;
/
SHOW ERRORS PROCEDURE pr_record_maintenance
