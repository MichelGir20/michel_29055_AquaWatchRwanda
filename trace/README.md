# Phase VI SQL Trace and TKPROF guide

**Student:** Michel Girinshuti · **ID:** 29055 · **Group:** Wednesday (WED)  
**Project:** AquaWatch Rwanda · **PDB:** WED_29055_MICHEL_AQUAWATCH_DB

## Important
Run each trace in a separate SQL Developer worksheet/session, connected as MICHEL_ADMIN to the project PDB. Do not invent or type expected TKPROF statistics into the report. Save the actual trace file and formatted output for each transaction.

## 1. Confirm database and trace location

```sql
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       SYS_CONTEXT('USERENV','SID') AS sid
FROM dual;

SELECT name, value
FROM v$diag_info
WHERE name IN ('Diag Trace','Default Trace File');
```

If access to V$DIAG_INFO is denied, ask the local DBA to grant the necessary read access or provide the trace directory. Do not grant broad DBA privileges to employee accounts.

## 2. Transaction A — analytical read workload

Enable trace, execute the query, then disable trace in the same session:

```sql
BEGIN
  DBMS_MONITOR.SESSION_TRACE_ENABLE(
    waits => TRUE,
    binds => TRUE
  );
END;
/

SELECT d.district_name,
       COUNT(DISTINCT wp.water_point_id) AS water_points,
       COUNT(DISTINCT fr.fault_report_id) AS fault_reports,
       COUNT(DISTINCT wo.work_order_id) AS work_orders
FROM districts d
JOIN sectors s ON s.district_id = d.district_id
JOIN cells c ON c.sector_id = s.sector_id
JOIN villages v ON v.cell_id = c.cell_id
JOIN water_points wp ON wp.village_id = v.village_id
LEFT JOIN fault_reports fr ON fr.water_point_id = wp.water_point_id
LEFT JOIN work_orders wo ON wo.fault_report_id = fr.fault_report_id
GROUP BY d.district_name
ORDER BY d.district_name;

BEGIN
  DBMS_MONITOR.SESSION_TRACE_DISABLE;
END;
/
```

Record the exact trace file path from V$DIAG_INFO after disabling trace.

## 3. Transaction B — controlled operational DML workload

This trace exercises a DML statement and its trigger/audit path. Use a test-only water point ID and an actual existing village and technology. The simulated Saturday date is controlled by MICHEL_ADMIN only.

```sql
DECLARE
  v_village_id    villages.village_id%TYPE;
  v_technology_id technologies.technology_id%TYPE;
  v_test_id       water_points.water_point_id%TYPE :=
    'TRACE6_' || TO_CHAR(SYSTIMESTAMP,'YYMMDDHH24MISSFF3');
  v_test_date     DATE := NEXT_DAY(TRUNC(SYSDATE)-1,'SATURDAY');
BEGIN
  SELECT MIN(village_id) INTO v_village_id FROM villages;
  SELECT MIN(technology_id) INTO v_technology_id FROM technologies;

  pkg_aquawatch_test_control.set_test_date(v_test_date);

  DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE);

  INSERT INTO water_points (
    water_point_id, village_id, technology_id,
    latitude, longitude, current_status, is_active
  )
  VALUES (
    v_test_id, v_village_id, v_technology_id,
    -2, 29, 'Unknown', 'Y'
  );

  UPDATE water_points
     SET current_status = 'Functional'
   WHERE water_point_id = v_test_id;

  DELETE FROM water_points
   WHERE water_point_id = v_test_id;

  COMMIT;

  DBMS_MONITOR.SESSION_TRACE_DISABLE;
  pkg_aquawatch_test_control.clear_test_date;
EXCEPTION
  WHEN OTHERS THEN
    BEGIN
      DBMS_MONITOR.SESSION_TRACE_DISABLE;
    EXCEPTION WHEN OTHERS THEN NULL;
    END;
    ROLLBACK;
    pkg_aquawatch_test_control.clear_test_date;
    RAISE;
END;
/
```

After the block, query `DML_ATTEMPT_AUDIT` for the three WATER_POINTS statements. Keep this test separate from the policy test evidence.

## 4. Format each trace with TKPROF

On the Windows machine where Oracle client utilities are installed, open Command Prompt. Locate `tkprof.exe` (commonly under an Oracle client or database home `bin` directory). Run the command with the exact trace-file path returned by Oracle:

```bat
tkprof "C:\path\to\transaction_A.trc" "C:\path\to\transaction_A_tkprof.txt" sys=no waits=yes sort=exeela,fchela
tkprof "C:\path\to\transaction_B.trc" "C:\path\to\transaction_B_tkprof.txt" sys=no waits=yes sort=exeela,fchela
```

The paths above are placeholders. Replace them with the real trace paths. Do not rename or overwrite the original trace files.

If `tkprof` is not recognized, it is not on PATH; locate the installed Oracle `tkprof.exe` or install/use the matching Oracle Database Client utilities. SQL Developer itself does not guarantee that TKPROF is installed.

## 5. What to compare

For the principal SQL statements in each output, record:
- Parse count and parse CPU/elapsed time.
- Execute count and execute CPU/elapsed time.
- Fetch count and fetch CPU/elapsed time.
- Disk reads, query/current buffer gets and rows processed.
- Wait events and total elapsed time where shown.

Compare like with like: Transaction A is an analytical read; Transaction B contains INSERT, UPDATE, DELETE and trigger/audit work. Explain the workload difference rather than claiming one is universally faster. Make tuning changes only when the actual plan, waits or logical/physical I/O justify them.
