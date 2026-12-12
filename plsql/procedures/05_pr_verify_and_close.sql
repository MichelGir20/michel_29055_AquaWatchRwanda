-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (as recorded in Phase IV scripts)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and Maintenance Prioritization System
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
CREATE OR REPLACE PROCEDURE pr_verify_and_close(
  p_work_order_id IN work_orders.work_order_id%TYPE,
  p_inspector_id IN app_users.user_id%TYPE,
  p_verified_result IN maintenance_records.verified_result%TYPE,
  p_verification_notes IN inspections.notes%TYPE,
  p_final_status IN OUT work_orders.status%TYPE
) IS
BEGIN
  pkg_aquawatch.pr_verify_and_close(p_work_order_id,p_inspector_id,p_verified_result,
    p_verification_notes,p_final_status);
EXCEPTION WHEN OTHERS THEN RAISE;
END pr_verify_and_close;
/
SHOW ERRORS PROCEDURE pr_verify_and_close
