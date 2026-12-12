-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (as recorded in Phase IV scripts)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and Maintenance Prioritization System
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
CREATE OR REPLACE PROCEDURE pr_record_inspection(
  p_water_point_id IN water_points.water_point_id%TYPE,
  p_inspector_id IN app_users.user_id%TYPE,
  p_inspection_type IN inspections.inspection_type%TYPE,
  p_planned_date IN inspections.planned_date%TYPE,
  p_condition_found IN inspections.condition_found%TYPE,
  p_notes IN inspections.notes%TYPE,
  p_inspection_id OUT inspections.inspection_id%TYPE,
  p_new_status IN OUT water_points.current_status%TYPE
) IS
BEGIN
  pkg_aquawatch.pr_record_inspection(p_water_point_id,p_inspector_id,p_inspection_type,
    p_planned_date,p_condition_found,p_notes,p_inspection_id,p_new_status);
EXCEPTION WHEN OTHERS THEN RAISE;
END pr_record_inspection;
/
SHOW ERRORS PROCEDURE pr_record_inspection
