-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Capture profit efficiency quartile analysis with PDB name.

SET SERVEROUTPUT ON
SET DEFINE ON
SET ECHO ON
SET PAGESIZE 200
SET LINESIZE 200
SET TRIMSPOOL ON
DEFINE project_root = C:\Users\IB\Downloads\MotoTrack_Oracle_PL_SQL_Project\MotoTrack_Oracle_PL_SQL_Project
COLUMN pdb_name NEW_VALUE phase5_pdb NOPRINT
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;
TTITLE LEFT 'MotoTrack Phase V - Profit Efficiency | PDB: &phase5_pdb' SKIP 2
SPOOL &project_root.\tests\results\09_window_efficiency.txt

@&project_root.\plsql\analytics\04_profit_efficiency_ntile.sql

TTITLE OFF
COLUMN pdb_name CLEAR
SPOOL OFF
