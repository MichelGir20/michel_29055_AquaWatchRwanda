-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (as recorded in Phase IV scripts)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and Maintenance Prioritization System
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
CREATE OR REPLACE PROCEDURE pr_open_work_order(
  p_fault_report_id IN fault_reports.fault_report_id%TYPE,
  p_technician_id IN technicians.technician_id%TYPE,
  p_work_order_id OUT work_orders.work_order_id%TYPE,
  p_report_status IN OUT fault_reports.status%TYPE
) IS
BEGIN
  pkg_aquawatch.pr_open_work_order(p_fault_report_id,p_technician_id,p_work_order_id,p_report_status);
EXCEPTION WHEN OTHERS THEN RAISE;
END pr_open_work_order;
/
SHOW ERRORS PROCEDURE pr_open_work_order
