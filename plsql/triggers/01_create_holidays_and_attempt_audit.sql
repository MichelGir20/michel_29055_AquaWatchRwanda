-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday (WED)
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : VI - Advanced Programming and Auditing
-- Script      : 01_create_holidays_and_attempt_audit.sql
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- Purpose     : Create the public-holiday calendar and policy-attempt audit.
-- =====================================================================
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
  v_pdb  VARCHAR2(128) := SYS_CONTEXT('USERENV','CON_NAME');
  v_user VARCHAR2(128) := SYS_CONTEXT('USERENV','SESSION_USER');
BEGIN
  IF LOWER(v_user) <> 'michel_admin'
     OR NOT REGEXP_LIKE(v_pdb, '_29055_michel_aquawatch_db$', 'i') THEN
    RAISE_APPLICATION_ERROR(-20100,
      'Run this script as MICHEL_ADMIN inside WED_29055_MICHEL_AQUAWATCH_DB.');
  END IF;
END;
/

-- HOLIDAYS stores dates announced in advance by the authorized administrator.
-- The check constraint ensures each holiday is stored as a date, without a time.
CREATE TABLE holidays (
  holiday_id   NUMBER GENERATED ALWAYS AS IDENTITY,
  holiday_date DATE NOT NULL,
  holiday_name VARCHAR2(100) NOT NULL,
  created_at   TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  created_by   VARCHAR2(128) DEFAULT SYS_CONTEXT('USERENV','SESSION_USER') NOT NULL,
  CONSTRAINT pk_holidays PRIMARY KEY (holiday_id),
  CONSTRAINT uq_holidays_date UNIQUE (holiday_date),
  CONSTRAINT ck_holidays_midnight CHECK (holiday_date = TRUNC(holiday_date)),
  CONSTRAINT ck_holidays_name CHECK (TRIM(holiday_name) IS NOT NULL)
) TABLESPACE aquawatch_data;

COMMENT ON TABLE holidays IS
  'Public holidays entered in advance; DML policy checks the exact attempted date.';
COMMENT ON COLUMN holidays.holiday_date IS
  'Calendar date of the public holiday, stored without a time component.';

-- This is deliberately separate from the Phase IV AUDIT_LOG:
-- AUDIT_LOG records row history; this table records the outcome of each DML
-- statement's date-policy check, including denied statements.
CREATE TABLE dml_attempt_audit (
  attempt_id       NUMBER GENERATED ALWAYS AS IDENTITY,
  db_user          VARCHAR2(128) NOT NULL,
  attempted_at     TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  table_name       VARCHAR2(128) NOT NULL,
  operation        VARCHAR2(10) NOT NULL,
  result           VARCHAR2(10) NOT NULL,
  error_message    VARCHAR2(1000),
  rows_affected    NUMBER,
  session_id       VARCHAR2(64),
  client_identifier VARCHAR2(64),
  CONSTRAINT pk_dml_attempt_audit PRIMARY KEY (attempt_id),
  CONSTRAINT ck_dml_attempt_operation
    CHECK (operation IN ('INSERT','UPDATE','DELETE')),
  CONSTRAINT ck_dml_attempt_result
    CHECK (result IN ('ALLOWED','DENIED')),
  CONSTRAINT ck_dml_attempt_rows
    CHECK (rows_affected IS NULL OR rows_affected >= 0)
) TABLESPACE aquawatch_data;

CREATE INDEX idx_dml_attempt_audit_time
  ON dml_attempt_audit (attempted_at) TABLESPACE aquawatch_idx;
CREATE INDEX idx_dml_attempt_audit_table_time
  ON dml_attempt_audit (table_name, attempted_at) TABLESPACE aquawatch_idx;

COMMENT ON TABLE dml_attempt_audit IS
  'Autonomous audit of INSERT, UPDATE and DELETE policy decisions on operational AquaWatch tables.';

PROMPT Phase VI holiday and DML-attempt audit tables created.
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV','SESSION_USER') AS schema_name
FROM dual;
