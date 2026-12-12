-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
CREATE OR REPLACE PACKAGE pkg_aquawatch AS
  /*
    Public API for AquaWatch's operational business rules.
    The package deliberately does not COMMIT. The caller owns the transaction.
  */

  PROCEDURE pr_record_inspection(
    p_water_point_id IN  water_points.water_point_id%TYPE,
    p_inspector_id   IN  app_users.user_id%TYPE,
    p_inspection_type IN inspections.inspection_type%TYPE,
    p_planned_date   IN  inspections.planned_date%TYPE,
    p_condition_found IN inspections.condition_found%TYPE,
    p_notes          IN  inspections.notes%TYPE,
    p_inspection_id  OUT inspections.inspection_id%TYPE,
    p_new_status     IN OUT water_points.current_status%TYPE
  );

  PROCEDURE pr_open_work_order(
    p_fault_report_id IN  fault_reports.fault_report_id%TYPE,
    p_technician_id   IN  technicians.technician_id%TYPE,
    p_work_order_id   OUT work_orders.work_order_id%TYPE,
    p_report_status   IN OUT fault_reports.status%TYPE
  );

  PROCEDURE pr_record_maintenance(
    p_work_order_id  IN  work_orders.work_order_id%TYPE,
    p_work_performed IN  maintenance_records.work_performed%TYPE,
    p_parts_used     IN  maintenance_records.parts_used%TYPE,
    p_reported_outcome IN maintenance_records.reported_outcome%TYPE,
    p_maintenance_id OUT maintenance_records.maintenance_id%TYPE
  );

  PROCEDURE pr_refresh_fault_priorities(
    p_rows_updated OUT NUMBER
  );

  PROCEDURE pr_verify_and_close(
    p_work_order_id IN work_orders.work_order_id%TYPE,
    p_inspector_id  IN app_users.user_id%TYPE,
    p_verified_result IN maintenance_records.verified_result%TYPE,
    p_verification_notes IN inspections.notes%TYPE,
    p_final_status IN OUT work_orders.status%TYPE
  );

  FUNCTION fn_service_score(
    p_water_point_id IN water_points.water_point_id%TYPE
  ) RETURN NUMBER;

  FUNCTION fn_functionality_rate(
    p_district_name IN districts.district_name%TYPE
  ) RETURN NUMBER;

  FUNCTION fn_priority_score(
    p_water_point_id IN water_points.water_point_id%TYPE
  ) RETURN NUMBER;

  FUNCTION fn_open_work_order_count(
    p_technician_id IN technicians.technician_id%TYPE
  ) RETURN NUMBER;
END pkg_aquawatch;
/
SHOW ERRORS PACKAGE pkg_aquawatch
