-- Name: Michel Girinshuti | Student ID: 29055 | Group: Wednesday (WED)
-- Project: AquaWatch Rwanda | Phase VII privilege smoke test
-- Run first as MICHEL_ADMIN in the AquaWatch PDB.
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') AS session_user
FROM dual;

SELECT grantee, privilege, table_name
FROM user_tab_privs_made
WHERE grantee='AQUAWATCH_APP'
ORDER BY table_name, privilege;

-- Then connect as AQUAWATCH_APP and run:
-- SELECT COUNT(*) FROM MICHEL_ADMIN.WATER_POINTS;
-- SELECT COUNT(*) FROM MICHEL_ADMIN.DML_ATTEMPT_AUDIT;
-- SELECT MICHEL_ADMIN.PKG_AQUAWATCH_APP_API.FN_PRIORITY_SCORE(
--   (SELECT MIN(water_point_id) FROM MICHEL_ADMIN.WATER_POINTS)
-- ) FROM dual;
-- Expected: SELECT and package function execute succeed.
-- Confirm AQUAWATCH_APP has EXECUTE on PKG_AQUAWATCH_APP_API only, not
-- PKG_AQUAWATCH or PKG_AQUAWATCH_PHASE6. Direct operational DML must not be granted.
-- Do not test destructive statements against project data.
