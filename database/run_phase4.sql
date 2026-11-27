-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Complete Phase IV after prepare_phase4.sql and all three SQL*Loader imports.
-- Run from the repository root as BLAISE_ADMIN in I_29289_BLAISE_MOTOTRACK_DB.

SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON

PROMPT Current PDB (from SYS_CONTEXT):
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

@database/dml/05_staging_load.sql
@database/dml/06_clean.sql
@database/dml/07_load_tables.sql
@database/ddl/03_indexes.sql
@database/ddl/04_views.sql
@database/tests/08_constraint_tests.sql
@database/tests/09_cascade_tests.sql
@database/tests/10_validation.sql
@queries/test_queries.sql
