-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (WED)
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : VII - Restricted application API
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- Purpose     : Expose only the inspection workflow and priority score
--               required by the Streamlit application.
-- =====================================================================
-- This package uses Oracle's default definer rights. AQUAWATCH_APP is
-- granted EXECUTE on this API only, not on the wider operational package.
CREATE OR REPLACE PACKAGE pkg_aquawatch_app_api AS
  FUNCTION fn_priority_score(
    p_water_point_id IN water_points.water_point_id%TYPE
  ) RETURN NUMBER;

  PROCEDURE pr_record_inspection(
    p_water_point_id IN water_points.water_point_id%TYPE,
    p_inspector_id IN app_users.user_id%TYPE,
    p_inspection_type IN inspections.inspection_type%TYPE,
    p_planned_date IN inspections.planned_date%TYPE,
    p_condition_found IN inspections.condition_found%TYPE,
    p_notes IN inspections.notes%TYPE,
    p_inspection_id OUT inspections.inspection_id%TYPE,
    p_new_status IN OUT water_points.current_status%TYPE
  );
END pkg_aquawatch_app_api;
/

CREATE OR REPLACE PACKAGE BODY pkg_aquawatch_app_api AS
  FUNCTION fn_priority_score(
    p_water_point_id IN water_points.water_point_id%TYPE
  ) RETURN NUMBER IS
  BEGIN
    RETURN pkg_aquawatch.fn_priority_score(p_water_point_id);
  END fn_priority_score;

  PROCEDURE pr_record_inspection(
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
    pkg_aquawatch.pr_record_inspection(
      p_water_point_id => p_water_point_id,
      p_inspector_id => p_inspector_id,
      p_inspection_type => p_inspection_type,
      p_planned_date => p_planned_date,
      p_condition_found => p_condition_found,
      p_notes => p_notes,
      p_inspection_id => p_inspection_id,
      p_new_status => p_new_status
    );
  END pr_record_inspection;
END pkg_aquawatch_app_api;
/

SHOW ERRORS PACKAGE pkg_aquawatch_app_api
SHOW ERRORS PACKAGE BODY pkg_aquawatch_app_api

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'PKG_AQUAWATCH_APP_API'
ORDER BY object_type;
