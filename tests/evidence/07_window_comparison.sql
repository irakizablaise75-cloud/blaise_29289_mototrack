-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Capture previous/next daily profit analysis with PDB name.

SET SERVEROUTPUT ON
SET DEFINE ON
SET ECHO ON
SET PAGESIZE 200
SET LINESIZE 200
SET TRIMSPOOL ON
DEFINE project_root = C:\Users\IB\Downloads\MotoTrack_Oracle_PL_SQL_Project\MotoTrack_Oracle_PL_SQL_Project
SPOOL &project_root.\tests\results\07_window_comparison.txt

@&project_root.\plsql\analytics\02_previous_next_daily_profit.sql

SPOOL OFF
