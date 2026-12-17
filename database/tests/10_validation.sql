-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Validate source and normalized counts, foreign keys, business keys,
--          powertrain measures, and enabled/validated constraint status.
-- Run as BLAISE_ADMIN after 07_load_tables.sql, 02_constraints.sql and 03_indexes.sql.

SET SERVEROUTPUT ON;
SET DEFINE OFF;
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

PROMPT === Current PDB ===
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

PROMPT === Source staging and normalized counts ===
SELECT 'STG_DAILY_BASELINE_FUEL' AS table_name, COUNT(*) AS row_count
FROM stg_daily_baseline_fuel
UNION ALL
SELECT 'STG_DAILY_TRANSITION_FUEL', COUNT(*)
FROM stg_daily_transition_fuel
UNION ALL
SELECT 'STG_DAILY_TRANSITION_ELECTRIC', COUNT(*)
FROM stg_daily_transition_electric
UNION ALL
SELECT 'RIDERS', COUNT(*) FROM riders
UNION ALL
SELECT 'SOURCE_GROUP', COUNT(*) FROM source_group
UNION ALL
SELECT 'MAINTENANCE_TYPE', COUNT(*) FROM maintenance_type
UNION ALL
SELECT 'DAILY_OPERATIONS', COUNT(*) FROM daily_operations;

PROMPT === Foreign-key orphan checks (all counts should be zero) ===
SELECT 'DAILY_OPERATIONS -> RIDERS' AS relationship, COUNT(*) AS orphan_rows
FROM daily_operations d
LEFT JOIN riders r ON r.rider_id = d.rider_id
WHERE r.rider_id IS NULL
UNION ALL
SELECT 'DAILY_OPERATIONS -> SOURCE_GROUP', COUNT(*)
FROM daily_operations d
LEFT JOIN source_group g ON g.group_code = d.source_group
WHERE g.group_code IS NULL
UNION ALL
SELECT 'MAINTENANCE_EVENTS -> RIDERS', COUNT(*)
FROM maintenance_events e
LEFT JOIN riders r ON r.rider_id = e.rider_id
WHERE r.rider_id IS NULL
UNION ALL
SELECT 'MAINTENANCE_EVENTS -> MAINTENANCE_TYPE', COUNT(*)
FROM maintenance_events e
LEFT JOIN maintenance_type t ON t.type_code = e.maintenance_type
WHERE e.maintenance_type IS NOT NULL
  AND t.type_code IS NULL;

PROMPT === Duplicate daily business key check (should be zero) ===
SELECT COUNT(*) AS duplicate_daily_key_groups
FROM (
    SELECT rider_id, source_group, operating_date
    FROM daily_operations
    GROUP BY rider_id, source_group, operating_date
    HAVING COUNT(*) > 1
);

PROMPT === Fuel/electric measure split violations (should be zero) ===
SELECT COUNT(*) AS invalid_powertrain_measure_rows
FROM daily_operations d
JOIN source_group g ON g.group_code = d.source_group
WHERE (g.powertrain = 'Fuel'
       AND (d.battery_swap_cost_kes IS NOT NULL OR d.kwh_charging IS NOT NULL))
   OR (g.powertrain = 'Electric'
       AND (d.fuel_cost_kes IS NOT NULL
            OR d.fuel_unit_cost_kes_per_l IS NOT NULL
            OR d.fuel_amount_l IS NOT NULL));

PROMPT === Constraint dictionary status (all should be ENABLED / VALIDATED) ===
SELECT constraint_name,
       constraint_type,
       table_name,
       status,
       validated
FROM user_constraints
WHERE table_name IN (
    'RIDERS', 'SOURCE_GROUP', 'DAILY_OPERATIONS', 'MAINTENANCE_TYPE',
    'MAINTENANCE_EVENTS', 'AUDIT_LOG'
)
ORDER BY table_name, constraint_type, constraint_name;

DECLARE
    l_baseline_staging NUMBER;
    l_transition_fuel_staging NUMBER;
    l_electric_staging NUMBER;
    l_riders NUMBER;
    l_groups NUMBER;
    l_types NUMBER;
    l_daily_rows NUMBER;
    l_orphans NUMBER;
    l_orphan_count NUMBER;
    l_duplicate_keys NUMBER;
    l_invalid_powertrain_rows NUMBER;
    l_invalid_constraints NUMBER;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'I_29289_BLAISE_MOTOTRACK_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20047,
            'Run validation in I_29289_BLAISE_MOTOTRACK_DB.');
    END IF;

    SELECT COUNT(*) INTO l_baseline_staging FROM stg_daily_baseline_fuel;
    SELECT COUNT(*) INTO l_transition_fuel_staging
    FROM stg_daily_transition_fuel;
    SELECT COUNT(*) INTO l_electric_staging
    FROM stg_daily_transition_electric;
    SELECT COUNT(*) INTO l_riders FROM riders;
    SELECT COUNT(*) INTO l_groups FROM source_group;
    SELECT COUNT(*) INTO l_types FROM maintenance_type;
    SELECT COUNT(*) INTO l_daily_rows FROM daily_operations;

    SELECT COUNT(*) INTO l_orphans
    FROM daily_operations d
    LEFT JOIN riders r ON r.rider_id = d.rider_id
    WHERE r.rider_id IS NULL;

    SELECT COUNT(*) INTO l_orphan_count
    FROM daily_operations d
    LEFT JOIN source_group g ON g.group_code = d.source_group
    WHERE g.group_code IS NULL;
    l_orphans := l_orphans + l_orphan_count;

    SELECT COUNT(*) INTO l_orphan_count
    FROM maintenance_events e
    LEFT JOIN riders r ON r.rider_id = e.rider_id
    WHERE r.rider_id IS NULL;
    l_orphans := l_orphans + l_orphan_count;

    SELECT COUNT(*) INTO l_orphan_count
    FROM maintenance_events e
    LEFT JOIN maintenance_type t ON t.type_code = e.maintenance_type
    WHERE e.maintenance_type IS NOT NULL
      AND t.type_code IS NULL;
    l_orphans := l_orphans + l_orphan_count;

    SELECT COUNT(*) INTO l_duplicate_keys
    FROM (
        SELECT rider_id, source_group, operating_date
        FROM daily_operations
        GROUP BY rider_id, source_group, operating_date
        HAVING COUNT(*) > 1
    );

    SELECT COUNT(*) INTO l_invalid_powertrain_rows
    FROM daily_operations d
    JOIN source_group g ON g.group_code = d.source_group
    WHERE (g.powertrain = 'Fuel'
           AND (d.battery_swap_cost_kes IS NOT NULL
                OR d.kwh_charging IS NOT NULL))
       OR (g.powertrain = 'Electric'
           AND (d.fuel_cost_kes IS NOT NULL
                OR d.fuel_unit_cost_kes_per_l IS NOT NULL
                OR d.fuel_amount_l IS NOT NULL));

    SELECT COUNT(*) INTO l_invalid_constraints
    FROM user_constraints
    WHERE table_name IN (
        'RIDERS', 'SOURCE_GROUP', 'DAILY_OPERATIONS', 'MAINTENANCE_TYPE',
        'MAINTENANCE_EVENTS', 'AUDIT_LOG'
    )
      AND (status <> 'ENABLED' OR validated <> 'VALIDATED');

    DBMS_OUTPUT.PUT_LINE(
        'Staging: baseline=' || l_baseline_staging
        || ', transition fuel=' || l_transition_fuel_staging
        || ', transition electric=' || l_electric_staging);
    DBMS_OUTPUT.PUT_LINE(
        'Normalized: riders=' || l_riders
        || ', groups=' || l_groups
        || ', maintenance types=' || l_types
        || ', daily operations=' || l_daily_rows);
    DBMS_OUTPUT.PUT_LINE(
        'Orphans=' || l_orphans
        || ', duplicate daily keys=' || l_duplicate_keys
        || ', invalid powertrain rows=' || l_invalid_powertrain_rows
        || ', disabled/not-validated constraints=' || l_invalid_constraints);

    IF l_baseline_staging <> 1480
       OR l_transition_fuel_staging <> 1150
       OR l_electric_staging <> 88
       OR l_riders <> 119
       OR l_groups <> 3
       OR l_types <> 5
       OR l_daily_rows <> 2718
       OR l_orphans <> 0
       OR l_duplicate_keys <> 0
       OR l_invalid_powertrain_rows <> 0
       OR l_invalid_constraints <> 0 THEN
        RAISE_APPLICATION_ERROR(
            -20048,
            'Phase IV validation failed. Review the counts and constraint status above.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Phase IV validation passed.');
END;
/
