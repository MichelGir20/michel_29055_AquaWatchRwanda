-- Name: Michel Girinshuti | Student ID: 29055 | Group: Wednesday (WED)
-- Project: AquaWatch Rwanda | Phase VII restricted Streamlit account
-- Run as MICHEL_ADMIN in WED_29055_MICHEL_AQUAWATCH_DB.
-- Creates a narrowly scoped API wrapper; does not expose the full operational package.
-- Replace the password locally before running. Never commit the edited password.
-- If AQUAWATCH_APP already exists, do not rerun CREATE USER; inspect and add only missing grants.
WHENEVER SQLERROR EXIT SQL.SQLCODE
CREATE USER aquawatch_app IDENTIFIED BY "REPLACE_WITH_A_STRONG_LOCAL_PASSWORD"
  DEFAULT TABLESPACE aquawatch_data
  TEMPORARY TABLESPACE aquawatch_temp
  QUOTA 0 ON aquawatch_data;
GRANT CREATE SESSION TO aquawatch_app;

GRANT SELECT ON districts TO aquawatch_app;
GRANT SELECT ON sectors TO aquawatch_app;
GRANT SELECT ON cells TO aquawatch_app;
GRANT SELECT ON villages TO aquawatch_app;
GRANT SELECT ON water_points TO aquawatch_app;
GRANT SELECT ON app_users TO aquawatch_app;
GRANT SELECT ON dml_attempt_audit TO aquawatch_app;
GRANT EXECUTE ON pkg_aquawatch_app_api TO aquawatch_app;

-- The app receives EXECUTE only on PKG_AQUAWATCH_APP_API, a wrapper exposing
-- only FN_PRIORITY_SCORE and PR_RECORD_INSPECTION. The full PKG_AQUAWATCH
-- package is deliberately not granted to the application account.
-- No direct DML privileges on operational tables.
-- Do not grant access to PKG_AQUAWATCH_TEST_CONTROL or the Phase VI test-date override.
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') AS schema_name
FROM dual;
