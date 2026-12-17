-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Load all raw daily CSV rows into text-only staging tables.
-- Run as BLAISE_ADMIN from the repository root in SQL*Plus. SQL*Loader must
-- be installed and available on PATH; enter a TNS/EZCONNECT service alias when
-- prompted. SQL*Loader prompts for the password without storing it in this file.

SET SERVEROUTPUT ON;
SET VERIFY OFF;
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

DECLARE
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'I_29289_BLAISE_MOTOTRACK_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20040,
            'Connect to I_29289_BLAISE_MOTOTRACK_DB before loading data.');
    END IF;
END;
/

PROMPT Existing staging data will be replaced by the three source CSV files.
TRUNCATE TABLE stg_daily_baseline_fuel;
TRUNCATE TABLE stg_daily_transition_fuel;
TRUNCATE TABLE stg_daily_transition_electric;

ACCEPT MOTOTRACK_SERVICE CHAR PROMPT 'Oracle TNS/EZCONNECT service alias: '

HOST sqlldr userid=BLAISE_ADMIN@&MOTOTRACK_SERVICE control=database\dml\05_baseline_fuel.ctl log=%TEMP%\mototrack_baseline.log bad=%TEMP%\mototrack_baseline.bad
HOST sqlldr userid=BLAISE_ADMIN@&MOTOTRACK_SERVICE control=database\dml\05_transition_fuel.ctl log=%TEMP%\mototrack_transition_fuel.log bad=%TEMP%\mototrack_transition_fuel.bad
HOST sqlldr userid=BLAISE_ADMIN@&MOTOTRACK_SERVICE control=database\dml\05_transition_electric.ctl log=%TEMP%\mototrack_transition_electric.log bad=%TEMP%\mototrack_transition_electric.bad

PROMPT === Staging row counts ===
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       'STG_DAILY_BASELINE_FUEL' AS table_name,
       COUNT(*) AS loaded_rows
FROM stg_daily_baseline_fuel
UNION ALL
SELECT SYS_CONTEXT('USERENV', 'CON_NAME'),
       'STG_DAILY_TRANSITION_FUEL',
       COUNT(*)
FROM stg_daily_transition_fuel
UNION ALL
SELECT SYS_CONTEXT('USERENV', 'CON_NAME'),
       'STG_DAILY_TRANSITION_ELECTRIC',
       COUNT(*)
FROM stg_daily_transition_electric;

DECLARE
    l_baseline_rows NUMBER;
    l_transition_fuel_rows NUMBER;
    l_transition_electric_rows NUMBER;
BEGIN
    SELECT COUNT(*) INTO l_baseline_rows FROM stg_daily_baseline_fuel;
    SELECT COUNT(*) INTO l_transition_fuel_rows FROM stg_daily_transition_fuel;
    SELECT COUNT(*) INTO l_transition_electric_rows
    FROM stg_daily_transition_electric;

    IF l_baseline_rows <> 1480
       OR l_transition_fuel_rows <> 1150
       OR l_transition_electric_rows <> 88 THEN
        RAISE_APPLICATION_ERROR(
            -20041,
            'Staging counts do not match the source files (1480, 1150, 88). Review SQL*Loader logs in %TEMP%.');
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'All 2718 source rows loaded into text-only staging tables.');
END;
/

UNDEFINE MOTOTRACK_SERVICE
