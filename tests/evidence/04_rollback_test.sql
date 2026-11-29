-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Capture rollback proof and edge test results with PDB name.

SET SERVEROUTPUT ON
SET DEFINE ON
SET ECHO ON
SET PAGESIZE 200
SET LINESIZE 200
SET TRIMSPOOL ON
DEFINE project_root = C:\Users\IB\Downloads\MotoTrack_Oracle_PL_SQL_Project\MotoTrack_Oracle_PL_SQL_Project
SPOOL &project_root.\tests\results\04_rollback_test.txt

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       test_name, expected, actual, passed
FROM mototrack_phase5_test_log
WHERE test_name LIKE 'ROLLBACK_%'
   OR test_name LIKE 'EDGE_%'
ORDER BY test_id;

SPOOL OFF
