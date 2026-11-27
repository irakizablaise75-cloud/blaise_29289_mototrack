-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase IV staging load preparation for the three original daily CSVs.
-- Run as BLAISE_ADMIN after 01_create_tables.sql; import CSVs before 06_clean.sql.

SET SERVEROUTPUT ON;

PROMPT Current PDB (from SYS_CONTEXT):
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

REM Run these commands from the repository root BEFORE this script's verification queries:
REM sqlldr BLAISE_ADMIN@I_29289_BLAISE_MOTOTRACK_DB control=03_sql/03_data_loading/baseline_fuel.ctl log=baseline_fuel.log
REM sqlldr BLAISE_ADMIN@I_29289_BLAISE_MOTOTRACK_DB control=03_sql/03_data_loading/transition_control_fuel.ctl log=transition_control_fuel.log
REM sqlldr BLAISE_ADMIN@I_29289_BLAISE_MOTOTRACK_DB control=03_sql/03_data_loading/transition_treatment_electric.ctl log=transition_treatment_electric.log
REM In SQL Developer, map source user_id to RIDER_CODE and source date to OPERATING_DATE.
REM The control files use OPTIONS (SKIP=1) so the CSV header is not imported.
REM For a repeat import, first run: TRUNCATE TABLE stg_daily_baseline_fuel;
REM                                 TRUNCATE TABLE stg_daily_transition_fuel;
REM                                 TRUNCATE TABLE stg_daily_transition_electric;

PROMPT === Staging row counts after import ===
SELECT 'BASELINE_FUEL' AS source_group, 1480 AS expected_rows,
       (SELECT COUNT(*) FROM stg_daily_baseline_fuel) AS staging_rows
FROM dual
UNION ALL
SELECT 'TRANSITION_CONTROL_FUEL', 1150,
       (SELECT COUNT(*) FROM stg_daily_transition_fuel) FROM dual
UNION ALL
SELECT 'TRANSITION_TREATMENT_ELECTRIC', 88,
       (SELECT COUNT(*) FROM stg_daily_transition_electric) FROM dual;

PROMPT === Staging sample: baseline fuel ===
SELECT * FROM stg_daily_baseline_fuel FETCH FIRST 5 ROWS ONLY;

PROMPT === Staging sample: transition control fuel ===
SELECT * FROM stg_daily_transition_fuel FETCH FIRST 5 ROWS ONLY;

PROMPT === Staging sample: transition treatment electric ===
SELECT * FROM stg_daily_transition_electric FETCH FIRST 5 ROWS ONLY;

PROMPT MotoTrack staging load prepared.
