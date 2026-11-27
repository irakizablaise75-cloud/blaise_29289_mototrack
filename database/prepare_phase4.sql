-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Create Phase IV core and staging tables before CSV import.
-- Run once as BLAISE_ADMIN in I_29289_BLAISE_MOTOTRACK_DB.

SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON

PROMPT Current PDB (from SYS_CONTEXT):
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

@database/ddl/01_create_tables.sql
@database/ddl/02_constraints.sql

PROMPT Phase IV tables and constraints are ready. Import the three CSV files before run_phase4.sql.
