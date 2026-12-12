-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
CREATE OR REPLACE PACKAGE BODY pkg_aquawatch AS

  -- Private helper: keeps role/active-account validation in one place.
  PROCEDURE assert_active_inspector(p_user_id IN app_users.user_id%TYPE) IS
    v_role app_users.role%TYPE;
    v_active app_users.is_active%TYPE;
  BEGIN
    SELECT role, is_active
      INTO v_role, v_active
      FROM app_users
     WHERE user_id = p_user_id;

    IF v_active <> 'Y' OR v_role <> 'Inspector' THEN
      RAISE_APPLICATION_ERROR(-20011,
        'The selected user must be an active Inspector.');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20012,
        'Inspector account was not found.');
  END assert_active_inspector;


  PROCEDURE pr_record_inspection(
    p_water_point_id IN  water_points.water_point_id%TYPE,
    p_inspector_id   IN  app_users.user_id%TYPE,
    p_inspection_type IN inspections.inspection_type%TYPE,
    p_planned_date   IN  inspections.planned_date%TYPE,
    p_condition_found IN inspections.condition_found%TYPE,
    p_notes          IN  inspections.notes%TYPE,
    p_inspection_id  OUT inspections.inspection_id%TYPE,
    p_new_status     IN OUT water_points.current_status%TYPE
  ) IS
    v_active water_points.is_active%TYPE;
  BEGIN
    SAVEPOINT sp_record_inspection;

    assert_active_inspector(p_inspector_id);

    SELECT is_active
      INTO v_active
      FROM water_points
     WHERE water_point_id = p_water_point_id
       FOR UPDATE;

    IF v_active <> 'Y' THEN
      RAISE_APPLICATION_ERROR(-20013,
        'Inspection rejected: the water point is decommissioned.');
    END IF;

    IF p_inspection_type IS NULL OR p_inspection_type NOT IN ('Routine','Fault','Verification') THEN
      RAISE_APPLICATION_ERROR(-20014, 'Invalid inspection type.');
    END IF;

    IF p_new_status IS NULL OR p_new_status NOT IN ('Functional','Needs maintenance','Unknown') THEN
      RAISE_APPLICATION_ERROR(-20015, 'Invalid water-point status.');
    END IF;

    INSERT INTO inspections(
      water_point_id, inspector_id, inspection_type, planned_date,
      actual_date, status, condition_found, notes
    )
    VALUES(
      p_water_point_id, p_inspector_id, p_inspection_type, p_planned_date,
      SYSDATE, 'Completed', p_condition_found, p_notes
    )
    RETURNING inspection_id INTO p_inspection_id;

    UPDATE water_points
       SET current_status = p_new_status,
           next_inspection_date = ADD_MONTHS(TRUNC(SYSDATE), 6)
     WHERE water_point_id = p_water_point_id;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      ROLLBACK TO sp_record_inspection;
      RAISE_APPLICATION_ERROR(-20016, 'Water point was not found.');
    WHEN DUP_VAL_ON_INDEX THEN
      ROLLBACK TO sp_record_inspection;
      RAISE_APPLICATION_ERROR(-20017,
        'A conflicting inspection record already exists.');
    WHEN OTHERS THEN
      ROLLBACK TO sp_record_inspection;
      RAISE;
  END pr_record_inspection;


  PROCEDURE pr_open_work_order(
    p_fault_report_id IN  fault_reports.fault_report_id%TYPE,
    p_technician_id   IN  technicians.technician_id%TYPE,
    p_work_order_id   OUT work_orders.work_order_id%TYPE,
    p_report_status   IN OUT fault_reports.status%TYPE
  ) IS
    v_report_status fault_reports.status%TYPE;
    v_technician_active technicians.is_active%TYPE;
    v_existing NUMBER;
  BEGIN
    SAVEPOINT sp_open_work_order;

    SELECT status
      INTO v_report_status
      FROM fault_reports
     WHERE fault_report_id = p_fault_report_id
       FOR UPDATE;

    IF v_report_status = 'Closed' THEN
      RAISE_APPLICATION_ERROR(-20021,
        'Cannot open a work order for a closed fault report.');
    END IF;

    SELECT is_active
      INTO v_technician_active
      FROM technicians
     WHERE technician_id = p_technician_id;

    IF v_technician_active <> 'Y' THEN
      RAISE_APPLICATION_ERROR(-20022,
        'The selected technician is inactive.');
    END IF;

    SELECT COUNT(*)
      INTO v_existing
      FROM work_orders
     WHERE fault_report_id = p_fault_report_id
       AND status IN ('Open','Reopened');

    IF v_existing > 0 THEN
      RAISE_APPLICATION_ERROR(-20023,
        'This fault report already has an open or reopened work order.');
    END IF;

    INSERT INTO work_orders(fault_report_id, technician_id, status)
    VALUES(p_fault_report_id, p_technician_id, 'Open')
    RETURNING work_order_id INTO p_work_order_id;

    UPDATE fault_reports
       SET status = 'In progress'
     WHERE fault_report_id = p_fault_report_id;

    p_report_status := 'In progress';

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      ROLLBACK TO sp_open_work_order;
      RAISE_APPLICATION_ERROR(-20024,
        'Fault report or technician was not found.');
    WHEN OTHERS THEN
      ROLLBACK TO sp_open_work_order;
      RAISE;
  END pr_open_work_order;


  PROCEDURE pr_record_maintenance(
    p_work_order_id  IN  work_orders.work_order_id%TYPE,
    p_work_performed IN  maintenance_records.work_performed%TYPE,
    p_parts_used     IN  maintenance_records.parts_used%TYPE,
    p_reported_outcome IN maintenance_records.reported_outcome%TYPE,
    p_maintenance_id OUT maintenance_records.maintenance_id%TYPE
  ) IS
    v_status work_orders.status%TYPE;
  BEGIN
    SAVEPOINT sp_record_maintenance;

    SELECT status
      INTO v_status
      FROM work_orders
     WHERE work_order_id = p_work_order_id
       FOR UPDATE;

    IF v_status NOT IN ('Open','Reopened') THEN
      RAISE_APPLICATION_ERROR(-20031,
        'Maintenance can only be recorded for an open or reopened work order.');
    END IF;

    IF p_reported_outcome IS NULL OR p_reported_outcome NOT IN ('Repaired','Not repaired') THEN
      RAISE_APPLICATION_ERROR(-20032, 'Invalid technician-reported outcome.');
    END IF;

    INSERT INTO maintenance_records(
      work_order_id, work_performed, parts_used, reported_outcome
    )
    VALUES(
      p_work_order_id, p_work_performed, p_parts_used, p_reported_outcome
    )
    RETURNING maintenance_id INTO p_maintenance_id;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      ROLLBACK TO sp_record_maintenance;
      RAISE_APPLICATION_ERROR(-20033, 'Work order was not found.');
    WHEN OTHERS THEN
      ROLLBACK TO sp_record_maintenance;
      RAISE;
  END pr_record_maintenance;



  PROCEDURE pr_refresh_fault_priorities(
    p_rows_updated OUT NUMBER
  ) IS
    -- Explicit cursor plus BULK COLLECT/FORALL reduces PL/SQL-to-SQL
    -- context switches when a queue contains many fault reports.
    CURSOR c_open_faults IS
      SELECT scored.fault_report_id,
             CASE
               WHEN scored.risk_score >= 7 THEN 'Critical'
               WHEN scored.risk_score >= 4 THEN 'High'
               WHEN scored.risk_score >= 2 THEN 'Medium'
               ELSE 'Low'
             END AS priority_class
        FROM (
          SELECT fr.fault_report_id,
                 pkg_aquawatch.fn_priority_score(fr.water_point_id) AS risk_score
            FROM fault_reports fr
           WHERE fr.status IN ('Open','Awaiting assignment','In progress')
        ) scored;

    TYPE t_fault_id_tab IS TABLE OF fault_reports.fault_report_id%TYPE
      INDEX BY PLS_INTEGER;
    TYPE t_priority_tab IS TABLE OF fault_reports.priority_class%TYPE
      INDEX BY PLS_INTEGER;
    l_fault_ids t_fault_id_tab;
    l_priorities t_priority_tab;
  BEGIN
    SAVEPOINT sp_refresh_priorities;
    p_rows_updated := 0;
    OPEN c_open_faults;
    LOOP
      FETCH c_open_faults BULK COLLECT INTO l_fault_ids, l_priorities LIMIT 100;
      EXIT WHEN l_fault_ids.COUNT = 0;

      FORALL i IN 1 .. l_fault_ids.COUNT
        UPDATE fault_reports
           SET priority_class = l_priorities(i)
         WHERE fault_report_id = l_fault_ids(i);

      p_rows_updated := p_rows_updated + SQL%ROWCOUNT;
    END LOOP;
    CLOSE c_open_faults;
  EXCEPTION
    WHEN OTHERS THEN
      IF c_open_faults%ISOPEN THEN
        CLOSE c_open_faults;
      END IF;
      ROLLBACK TO sp_refresh_priorities;
      RAISE;
  END pr_refresh_fault_priorities;


  PROCEDURE pr_verify_and_close(
    p_work_order_id IN work_orders.work_order_id%TYPE,
    p_inspector_id  IN app_users.user_id%TYPE,
    p_verified_result IN maintenance_records.verified_result%TYPE,
    p_verification_notes IN inspections.notes%TYPE,
    p_final_status IN OUT work_orders.status%TYPE
  ) IS
    v_fault_id fault_reports.fault_report_id%TYPE;
    v_water_point_id water_points.water_point_id%TYPE;
    v_maintenance_id maintenance_records.maintenance_id%TYPE;
    v_old_status work_orders.status%TYPE;
    v_inspection_id inspections.inspection_id%TYPE;
  BEGIN
    SAVEPOINT sp_verify_close;

    assert_active_inspector(p_inspector_id);

    SELECT wo.fault_report_id, fr.water_point_id, wo.status
      INTO v_fault_id, v_water_point_id, v_old_status
      FROM work_orders wo
      JOIN fault_reports fr ON fr.fault_report_id = wo.fault_report_id
     WHERE wo.work_order_id = p_work_order_id
       FOR UPDATE OF wo.status;

    IF v_old_status NOT IN ('Open','Reopened') THEN
      RAISE_APPLICATION_ERROR(-20041,
        'Only an open or reopened work order can be verified.');
    END IF;

    IF p_verified_result IS NULL OR p_verified_result NOT IN ('Working','Not working') THEN
      RAISE_APPLICATION_ERROR(-20042, 'Verification must be Working or Not working.');
    END IF;

    BEGIN
      SELECT mr.maintenance_id
        INTO v_maintenance_id
        FROM maintenance_records mr
       WHERE mr.maintenance_id = (
         SELECT maintenance_id
           FROM (
             SELECT maintenance_id
               FROM maintenance_records
              WHERE work_order_id = p_work_order_id
                AND verified_result IS NULL
              ORDER BY attempt_date DESC, maintenance_id DESC
           )
          WHERE ROWNUM = 1
       )
       FOR UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20043,
          'No unverified maintenance attempt exists for this work order.');
    END;

    INSERT INTO inspections(
      water_point_id, fault_report_id, inspector_id, inspection_type,
      planned_date, actual_date, status, condition_found, notes
    )
    VALUES(
      v_water_point_id, v_fault_id, p_inspector_id, 'Verification',
      TRUNC(SYSDATE), SYSDATE, 'Completed',
      CASE p_verified_result WHEN 'Working' THEN 'Functional' ELSE 'Needs maintenance' END,
      p_verification_notes
    )
    RETURNING inspection_id INTO v_inspection_id;

    UPDATE maintenance_records
       SET verified_result = p_verified_result,
           verification_inspection_id = v_inspection_id
     WHERE maintenance_id = v_maintenance_id;

    IF p_verified_result = 'Working' THEN
      UPDATE work_orders
         SET status = 'Closed', closed_date = SYSDATE, reopen_reason = NULL
       WHERE work_order_id = p_work_order_id;

      UPDATE fault_reports
         SET status = 'Closed', closed_date = SYSDATE,
             outcome = 'Repair independently verified as working.'
       WHERE fault_report_id = v_fault_id;

      UPDATE water_points
         SET current_status = 'Functional'
       WHERE water_point_id = v_water_point_id;

      p_final_status := 'Closed';
    ELSE
      UPDATE work_orders
         SET status = 'Reopened', closed_date = NULL,
             reopen_reason = 'Independent verification found the water point is not working.'
       WHERE work_order_id = p_work_order_id;

      UPDATE fault_reports
         SET status = 'In progress', closed_date = NULL, outcome = NULL
       WHERE fault_report_id = v_fault_id;

      UPDATE water_points
         SET current_status = 'Needs maintenance'
       WHERE water_point_id = v_water_point_id;

      p_final_status := 'Reopened';
    END IF;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      ROLLBACK TO sp_verify_close;
      RAISE_APPLICATION_ERROR(-20044, 'Work order was not found.');
    WHEN OTHERS THEN
      ROLLBACK TO sp_verify_close;
      RAISE;
  END pr_verify_and_close;


  FUNCTION fn_service_score(
    p_water_point_id IN water_points.water_point_id%TYPE
  ) RETURN NUMBER IS
    v_score NUMBER;
  BEGIN
    SELECT
        CASE WHEN t.is_improved = 'Y' THEN 1 ELSE 0 END
      + CASE WHEN o.source_protected = 'Y' THEN 1 ELSE 0 END
      + CASE WHEN o.meets_users_standard = 'Y' THEN 1 ELSE 0 END
      + CASE WHEN o.out_of_service_one_day_or_less_per_month = 'Y' THEN 1 ELSE 0 END
      + CASE WHEN o.water_available_on_visit = 'Y' THEN 1 ELSE 0 END
      + CASE WHEN o.meets_quantity_standard = 'Y' THEN 1 ELSE 0 END
      + CASE WHEN o.meets_quality_standard = 'Y' THEN 1 ELSE 0 END
      + CASE WHEN o.good_overall_condition = 'Y' THEN 1 ELSE 0 END
      INTO v_score
      FROM water_points wp
      JOIN technologies t ON t.technology_id = wp.technology_id
      JOIN (
        SELECT so.*,
               ROW_NUMBER() OVER(
                 PARTITION BY so.water_point_id
                 ORDER BY so.observation_date DESC, so.observation_id DESC
               ) rn
          FROM survey_observations so
      ) o ON o.water_point_id = wp.water_point_id AND o.rn = 1
     WHERE wp.water_point_id = p_water_point_id;

    RETURN v_score;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20051,
        'Service score unavailable: water point or survey observation not found.');
    WHEN TOO_MANY_ROWS THEN
      RAISE_APPLICATION_ERROR(-20052,
        'Data integrity error: more than one latest observation was returned.');
    WHEN OTHERS THEN
      RAISE;
  END fn_service_score;


  FUNCTION fn_functionality_rate(
    p_district_name IN districts.district_name%TYPE
  ) RETURN NUMBER IS
    v_rate NUMBER;
  BEGIN
    SELECT ROUND(
             100 * SUM(CASE WHEN o.good_overall_condition = 'Y' THEN 1 ELSE 0 END)
                 / NULLIF(SUM(CASE WHEN o.good_overall_condition IN ('Y','N') THEN 1 ELSE 0 END),0),
             2)
      INTO v_rate
      FROM districts d
      JOIN sectors s ON s.district_id = d.district_id
      JOIN cells c ON c.sector_id = s.sector_id
      JOIN villages v ON v.cell_id = c.cell_id
      JOIN water_points wp ON wp.village_id = v.village_id
      JOIN (
        SELECT water_point_id, good_overall_condition,
               ROW_NUMBER() OVER(
                 PARTITION BY water_point_id
                 ORDER BY observation_date DESC, observation_id DESC
               ) rn
          FROM survey_observations
      ) o ON o.water_point_id = wp.water_point_id AND o.rn = 1
     WHERE UPPER(d.district_name) = UPPER(TRIM(p_district_name))
     GROUP BY d.district_name;

    IF v_rate IS NULL THEN
      RAISE_APPLICATION_ERROR(-20054,
        'Functionality rate cannot be calculated because no valid observations exist.');
    END IF;
    RETURN v_rate;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20053,
        'District not found or it has no observations.');
    WHEN ZERO_DIVIDE THEN
      RAISE_APPLICATION_ERROR(-20054,
        'Functionality rate cannot be calculated because no valid observations exist.');
    WHEN OTHERS THEN
      RAISE;
  END fn_functionality_rate;


  FUNCTION fn_priority_score(
    p_water_point_id IN water_points.water_point_id%TYPE
  ) RETURN NUMBER IS
    v_score NUMBER;
  BEGIN
    SELECT
        CASE WHEN o.good_overall_condition = 'N' THEN 4 ELSE 0 END
      + CASE WHEN o.water_available_on_visit = 'N' THEN 3 ELSE 0 END
      + CASE WHEN o.functional_over_3_months = 'N' THEN 2 ELSE 0 END
      + CASE WHEN o.out_of_service_or_broken = 'Y' THEN 1 ELSE 0 END
      INTO v_score
      FROM (
        SELECT so.*,
               ROW_NUMBER() OVER(
                 PARTITION BY so.water_point_id
                 ORDER BY so.observation_date DESC, so.observation_id DESC
               ) rn
          FROM survey_observations so
      ) o
     WHERE o.water_point_id = p_water_point_id
       AND o.rn = 1;

    RETURN v_score;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20055,
        'Priority score unavailable: water point or observation not found.');
    WHEN OTHERS THEN
      RAISE;
  END fn_priority_score;


  FUNCTION fn_open_work_order_count(
    p_technician_id IN technicians.technician_id%TYPE
  ) RETURN NUMBER IS
    v_count NUMBER;
    v_exists NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_exists
      FROM technicians
     WHERE technician_id = p_technician_id;

    IF v_exists = 0 THEN
      RAISE_APPLICATION_ERROR(-20056, 'Technician was not found.');
    END IF;

    SELECT COUNT(*)
      INTO v_count
      FROM work_orders
     WHERE technician_id = p_technician_id
       AND status IN ('Open','Reopened');

    RETURN v_count;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END fn_open_work_order_count;

END pkg_aquawatch;
/
SHOW ERRORS PACKAGE BODY pkg_aquawatch
