-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Capture explicit-cursor rider summary with PDB name.

SET SERVEROUTPUT ON
SET DEFINE ON
SET ECHO ON
SET PAGESIZE 200
SET LINESIZE 200
SET TRIMSPOOL ON
DEFINE project_root = C:\Users\IB\Downloads\MotoTrack_Oracle_PL_SQL_Project\MotoTrack_Oracle_PL_SQL_Project
SPOOL &project_root.\tests\results\05_explicit_cursor.txt

EXECUTE prc_print_rider_summary('579236');

SPOOL OFF
