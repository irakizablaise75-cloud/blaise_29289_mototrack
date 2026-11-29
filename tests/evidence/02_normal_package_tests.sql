-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Capture normal procedure and function test results with PDB name.

SET SERVEROUTPUT ON
SET DEFINE ON
SET ECHO ON
SET PAGESIZE 200
SET LINESIZE 200
SET TRIMSPOOL ON
DEFINE project_root = C:\Users\IB\Downloads\MotoTrack_Oracle_PL_SQL_Project\MotoTrack_Oracle_PL_SQL_Project
SPOOL &project_root.\tests\results\02_normal_package_tests.txt

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       test_name, expected, actual, passed
FROM mototrack_phase5_test_log
WHERE test_name = 'NORMAL_PROCEDURES_AND_FUNCTIONS';

SPOOL OFF
