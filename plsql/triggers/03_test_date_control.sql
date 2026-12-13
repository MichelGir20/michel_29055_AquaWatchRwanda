-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (WED)
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : VI - Advanced Programming and Auditing
-- Script      : 03_test_date_control.sql
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- Purpose     : Restricted test-only date override for trigger testing.
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PACKAGE pkg_aquawatch_test_control AS
  PROCEDURE set_test_date(p_test_date IN DATE);
  PROCEDURE clear_test_date;
END pkg_aquawatch_test_control;
/

CREATE OR REPLACE PACKAGE BODY pkg_aquawatch_test_control AS
  PROCEDURE assert_admin IS
  BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'MICHEL_ADMIN' THEN
      RAISE_APPLICATION_ERROR(-20091,
        'Only MICHEL_ADMIN may activate the Phase VI test-date override.');
    END IF;
  END assert_admin;

  PROCEDURE set_test_date(p_test_date IN DATE) IS
  BEGIN
    assert_admin;
    IF p_test_date IS NULL THEN
      RAISE_APPLICATION_ERROR(-20092,'A test date is required.');
    END IF;
    DBMS_SESSION.SET_CONTEXT(
      'AQUAWATCH_TEST_CTX','TEST_DATE',
      TO_CHAR(TRUNC(p_test_date),'YYYY-MM-DD'));
  END set_test_date;

  PROCEDURE clear_test_date IS
  BEGIN
    assert_admin;
    DBMS_SESSION.CLEAR_CONTEXT('AQUAWATCH_TEST_CTX',NULL,'TEST_DATE');
  END clear_test_date;
END pkg_aquawatch_test_control;
/

-- Create the trusted context only after its package specification exists.
CREATE CONTEXT aquawatch_test_ctx
  USING pkg_aquawatch_test_control;

SHOW ERRORS PACKAGE pkg_aquawatch_test_control
SHOW ERRORS PACKAGE BODY pkg_aquawatch_test_control

PROMPT Test-date override is available only through the trusted admin package.
PROMPT Do not grant EXECUTE on PKG_AQUAWATCH_TEST_CONTROL to employee roles.
