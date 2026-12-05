-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Run the Phase VI setup and compile checks.

SET SERVEROUTPUT ON;
WHENEVER SQLERROR EXIT FAILURE;

PROMPT Current PDB:
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

@@triggers/00_create_phase6_objects.sql
@@triggers/00a_pkg_mototrack_test_clock.sql
@@triggers/01_fn_mototrack_restricted.sql
@@triggers/02_trg_simple_restrictions.sql
@@triggers/03_trg_compound_daily_operations.sql

COLUMN object_name FORMAT A40
COLUMN object_type FORMAT A20
SELECT owner, object_name, object_type, status
FROM all_objects
WHERE owner = SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA')
  AND object_name IN (
    'PKG_MOTOTRACK_TEST_CLOCK',
    'FN_MOTOTRACK_IS_RESTRICTED',
    'PRC_LOG_MOTOTRACK_SECURITY_ATTEMPT',
    'PRC_LOG_PHASE6_TEST_RESULT',
    'TRG_RIDERS_WRITE_RESTRICTION',
    'TRG_MAINTENANCE_EVENTS_WRITE_RESTRICTION',
    'TRG_DAILY_OPERATIONS_WRITE_RESTRICTION'
)
ORDER BY object_type, object_name;

SELECT owner, name, type, line, position, text
FROM all_errors
WHERE owner = SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA')
  AND (name LIKE '%MOTOTRACK%' OR name LIKE 'TRG_%WRITE_RESTRICTION')
ORDER BY name, type, line, position;
