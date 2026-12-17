-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Load parent lookup tables, riders and normalized daily facts.
-- Run as BLAISE_ADMIN after 06_clean.sql and before Phase VI trigger creation.

SET SERVEROUTPUT ON;
SET DEFINE OFF;
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

DECLARE
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'I_29289_BLAISE_MOTOTRACK_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20043,
            'Connect to I_29289_BLAISE_MOTOTRACK_DB before loading tables.');
    END IF;
END;
/

PROMPT === Load source-group parent rows ===
MERGE INTO source_group target
USING (
    SELECT 'BASELINE_FUEL' AS group_code,
           'Baseline fuel' AS group_name,
           'Baseline' AS study_phase,
           'Fuel' AS powertrain,
           'Baseline' AS control_role,
           DATE '2023-11-13' AS start_date,
           DATE '2023-11-26' AS end_date
    FROM dual
    UNION ALL
    SELECT 'TRANSITION_CONTROL_FUEL',
           'Transition control fuel',
           'Transition',
           'Fuel',
           'Control',
           DATE '2023-12-10',
           DATE '2023-12-21'
    FROM dual
    UNION ALL
    SELECT 'TRANSITION_TREATMENT_ELECTRIC',
           'Transition treatment electric',
           'Transition',
           'Electric',
           'Treatment',
           DATE '2023-12-10',
           DATE '2023-12-21'
    FROM dual
) source
ON (target.group_code = source.group_code)
WHEN MATCHED THEN UPDATE SET
    target.group_name = source.group_name,
    target.study_phase = source.study_phase,
    target.powertrain = source.powertrain,
    target.control_role = source.control_role,
    target.start_date = source.start_date,
    target.end_date = source.end_date
WHEN NOT MATCHED THEN INSERT (
    group_code, group_name, study_phase, powertrain, control_role,
    start_date, end_date
) VALUES (
    source.group_code, source.group_name, source.study_phase,
    source.powertrain, source.control_role, source.start_date, source.end_date
);

PROMPT === Load maintenance-type lookup rows ===
MERGE INTO maintenance_type target
USING (
    SELECT 'OIL' AS type_code,
           'Oil and lubricant change' AS type_name,
           'Engine oil and filter' AS description
    FROM dual
    UNION ALL
    SELECT 'TYRE', 'Tyre repair or replacement', 'Puncture or worn tyre'
    FROM dual
    UNION ALL
    SELECT 'BRAKE', 'Brake service', 'Pads, discs or fluid'
    FROM dual
    UNION ALL
    SELECT 'ENGINE', 'Engine service', 'Tuning or repair'
    FROM dual
    UNION ALL
    SELECT 'OTHER', 'Other maintenance', 'Any other maintenance event'
    FROM dual
) source
ON (target.type_code = source.type_code)
WHEN MATCHED THEN UPDATE SET
    target.type_name = source.type_name,
    target.description = source.description
WHEN NOT MATCHED THEN INSERT (type_code, type_name, description)
VALUES (source.type_code, source.type_name, source.description);

PROMPT === Load distinct riders from all staging tables ===
MERGE INTO riders target
USING (
    SELECT UPPER(TRIM(rider_code)) AS rider_code
    FROM (
        SELECT rider_code FROM stg_daily_baseline_fuel
        UNION ALL
        SELECT rider_code FROM stg_daily_transition_fuel
        UNION ALL
        SELECT rider_code FROM stg_daily_transition_electric
    )
    WHERE rider_code IS NOT NULL
    GROUP BY UPPER(TRIM(rider_code))
) source
ON (target.rider_code = source.rider_code)
WHEN NOT MATCHED THEN
    INSERT (rider_code) VALUES (source.rider_code);

PROMPT === Load normalized daily operations ===
MERGE INTO daily_operations target
USING (
    WITH raw_rows AS (
        SELECT rider_code,
               'BASELINE_FUEL' AS source_group,
               operating_date,
               distance_km,
               duration_min,
               idle_time_min,
               revenue_kes,
               maintenance_kes,
               fuel_cost_kes,
               fuel_unit_cost_kes_per_l,
               fuel_amount_l,
               CAST(NULL AS VARCHAR2(50)) AS battery_swap_cost_kes,
               CAST(NULL AS VARCHAR2(50)) AS kwh_charging
        FROM stg_daily_baseline_fuel
        UNION ALL
        SELECT rider_code,
               'TRANSITION_CONTROL_FUEL',
               operating_date,
               distance_km,
               duration_min,
               idle_time_min,
               revenue_kes,
               maintenance_kes,
               fuel_cost_kes,
               fuel_unit_cost_kes_per_l,
               fuel_amount_l,
               CAST(NULL AS VARCHAR2(50)),
               CAST(NULL AS VARCHAR2(50))
        FROM stg_daily_transition_fuel
        UNION ALL
        SELECT rider_code,
               'TRANSITION_TREATMENT_ELECTRIC',
               operating_date,
               distance_km,
               duration_min,
               idle_time_min,
               revenue_kes,
               maintenance_kes,
               CAST(NULL AS VARCHAR2(50)),
               CAST(NULL AS VARCHAR2(50)),
               CAST(NULL AS VARCHAR2(50)),
               battery_swap_cost_kes,
               kwh_charging
        FROM stg_daily_transition_electric
    ),
    converted_rows AS (
        SELECT UPPER(TRIM(rider_code)) AS rider_code,
               source_group,
               TO_DATE(operating_date, 'FXYYYY-MM-DD') AS operating_date,
               TO_NUMBER(distance_km, '999999999999999999D999999999999',
                         'NLS_NUMERIC_CHARACTERS=''.,''') AS distance_km,
               TO_NUMBER(duration_min, '999999999999999999D999999999999',
                         'NLS_NUMERIC_CHARACTERS=''.,''') AS duration_min,
               TO_NUMBER(idle_time_min, '999999999999999999D999999999999',
                         'NLS_NUMERIC_CHARACTERS=''.,''') AS idle_time_min,
               TO_NUMBER(revenue_kes, '999999999999999999D999999999999',
                         'NLS_NUMERIC_CHARACTERS=''.,''') AS revenue_kes,
               TO_NUMBER(maintenance_kes, '999999999999999999D999999999999',
                         'NLS_NUMERIC_CHARACTERS=''.,''') AS maintenance_kes,
               TO_NUMBER(fuel_cost_kes, '999999999999999999D999999999999',
                         'NLS_NUMERIC_CHARACTERS=''.,''') AS fuel_cost_kes,
               TO_NUMBER(fuel_unit_cost_kes_per_l,
                         '999999999999999999D999999999999',
                         'NLS_NUMERIC_CHARACTERS=''.,''')
                   AS fuel_unit_cost_kes_per_l,
               TO_NUMBER(fuel_amount_l, '999999999999999999D999999999999',
                         'NLS_NUMERIC_CHARACTERS=''.,''') AS fuel_amount_l,
               TO_NUMBER(battery_swap_cost_kes,
                         '999999999999999999D999999999999',
                         'NLS_NUMERIC_CHARACTERS=''.,''')
                   AS battery_swap_cost_kes,
               TO_NUMBER(kwh_charging, '999999999999999999D999999999999',
                         'NLS_NUMERIC_CHARACTERS=''.,''') AS kwh_charging
        FROM raw_rows
    )
    SELECT r.rider_id,
           c.source_group,
           c.operating_date,
           c.distance_km,
           c.duration_min,
           c.idle_time_min,
           c.revenue_kes,
           c.maintenance_kes,
           c.fuel_cost_kes,
           c.fuel_unit_cost_kes_per_l,
           c.fuel_amount_l,
           c.battery_swap_cost_kes,
           c.kwh_charging
    FROM converted_rows c
    JOIN riders r ON r.rider_code = c.rider_code
) source
ON (
    target.rider_id = source.rider_id
    AND target.source_group = source.source_group
    AND target.operating_date = source.operating_date
)
WHEN MATCHED THEN UPDATE SET
    target.distance_km = source.distance_km,
    target.duration_min = source.duration_min,
    target.idle_time_min = source.idle_time_min,
    target.revenue_kes = source.revenue_kes,
    target.maintenance_kes = source.maintenance_kes,
    target.fuel_cost_kes = source.fuel_cost_kes,
    target.fuel_unit_cost_kes_per_l = source.fuel_unit_cost_kes_per_l,
    target.fuel_amount_l = source.fuel_amount_l,
    target.battery_swap_cost_kes = source.battery_swap_cost_kes,
    target.kwh_charging = source.kwh_charging
WHEN NOT MATCHED THEN INSERT (
    rider_id, source_group, operating_date, distance_km, duration_min,
    idle_time_min, revenue_kes, maintenance_kes, fuel_cost_kes,
    fuel_unit_cost_kes_per_l, fuel_amount_l, battery_swap_cost_kes,
    kwh_charging
) VALUES (
    source.rider_id, source.source_group, source.operating_date,
    source.distance_km, source.duration_min, source.idle_time_min,
    source.revenue_kes, source.maintenance_kes, source.fuel_cost_kes,
    source.fuel_unit_cost_kes_per_l, source.fuel_amount_l,
    source.battery_swap_cost_kes, source.kwh_charging
);

COMMIT;

PROMPT === Loaded normalized table counts ===
SELECT 'RIDERS' AS table_name, COUNT(*) AS row_count FROM riders
UNION ALL
SELECT 'SOURCE_GROUP', COUNT(*) FROM source_group
UNION ALL
SELECT 'MAINTENANCE_TYPE', COUNT(*) FROM maintenance_type
UNION ALL
SELECT 'DAILY_OPERATIONS', COUNT(*) FROM daily_operations;

PROMPT Parent tables were loaded before DAILY_OPERATIONS. Daily maintenance
PROMPT remains an aggregate; no maintenance event rows were inferred.
