-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (as recorded in Phase IV scripts)
-- Project     : AquaWatch Rwanda - Rural Water Point Reliability and Maintenance Prioritization System
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
-- Run with SQL Developer's F5 (Run Script). If relative @@ paths are not resolved
-- from this file's directory, execute the numbered scripts individually as listed
-- in plsql/README.md.
@@packages/01_pkg_aquawatch_spec.sql
@@packages/02_pkg_aquawatch_body.sql
@@procedures/01_pr_record_inspection.sql
@@procedures/02_pr_open_work_order.sql
@@procedures/03_pr_record_maintenance.sql
@@procedures/04_pr_refresh_fault_priorities.sql
@@procedures/05_pr_verify_and_close.sql
@@functions/01_fn_service_score.sql
@@functions/02_fn_functionality_rate.sql
@@functions/03_fn_priority_score.sql
@@functions/04_fn_open_work_order_count.sql
