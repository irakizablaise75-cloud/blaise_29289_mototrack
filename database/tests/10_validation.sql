-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase IV validation: counts, orphans, constraints and report queries.
-- Run as BLAISE_ADMIN after 07_load_tables.sql and 04_views.sql.

SET SERVEROUTPUT ON;
COLUMN pdb_name FORMAT A32;

PROMPT === MotoTrack Phase IV validation ===
PROMPT === Staging versus loaded row counts ===
WITH staging_counts AS (
    SELECT 'BASELINE_FUEL' AS source_group,
           (SELECT COUNT(*) FROM stg_daily_baseline_fuel) AS staging_rows,
           (SELECT COUNT(*) FROM daily_operations WHERE source_group = 'BASELINE_FUEL') AS loaded_rows,
           1480 AS expected_rows
    FROM dual
    UNION ALL
    SELECT 'TRANSITION_CONTROL_FUEL',
           (SELECT COUNT(*) FROM stg_daily_transition_fuel),
           (SELECT COUNT(*) FROM daily_operations WHERE source_group = 'TRANSITION_CONTROL_FUEL'),
           1150
    FROM dual
    UNION ALL
    SELECT 'TRANSITION_TREATMENT_ELECTRIC',
           (SELECT COUNT(*) FROM stg_daily_transition_electric),
           (SELECT COUNT(*) FROM daily_operations WHERE source_group = 'TRANSITION_TREATMENT_ELECTRIC'),
           88
    FROM dual
)
SELECT CASE WHEN ROW_NUMBER() OVER (ORDER BY source_group) = 1
            THEN SYS_CONTEXT('USERENV', 'CON_NAME') END AS pdb_name,
       source_group, staging_rows, loaded_rows, expected_rows
FROM staging_counts
ORDER BY source_group;

PROMPT === Core table counts ===
WITH core_counts AS (
    SELECT 'RIDERS' AS table_name, COUNT(*) AS row_count, 119 AS expected_rows FROM riders
    UNION ALL SELECT 'SOURCE_GROUP', COUNT(*), 3 FROM source_group
    UNION ALL SELECT 'DAILY_OPERATIONS', COUNT(*), 2718 FROM daily_operations
    UNION ALL SELECT 'MAINTENANCE_TYPE', COUNT(*), 5 FROM maintenance_type
)
SELECT CASE WHEN ROW_NUMBER() OVER (ORDER BY table_name) = 1
            THEN SYS_CONTEXT('USERENV', 'CON_NAME') END AS pdb_name,
       table_name, row_count, expected_rows
FROM core_counts
ORDER BY table_name;

PROMPT === Orphan and duplicate checks ===
WITH orphan_checks AS (
    SELECT 'Daily rows without rider' AS check_name, COUNT(*) AS failures
    FROM daily_operations d
    LEFT JOIN riders r ON r.rider_id = d.rider_id
    WHERE r.rider_id IS NULL
    UNION ALL
    SELECT 'Daily rows without group', COUNT(*)
    FROM daily_operations d
    LEFT JOIN source_group g ON g.group_code = d.source_group
    WHERE g.group_code IS NULL
    UNION ALL
    SELECT 'Duplicate daily keys', COUNT(*)
    FROM (
        SELECT rider_id, source_group, operating_date
        FROM daily_operations
        GROUP BY rider_id, source_group, operating_date
        HAVING COUNT(*) > 1
    )
    UNION ALL
    SELECT 'Invalid fuel/electric split', COUNT(*)
    FROM daily_operations
    WHERE (source_group IN ('BASELINE_FUEL', 'TRANSITION_CONTROL_FUEL')
           AND (battery_swap_cost_kes IS NOT NULL OR kwh_charging IS NOT NULL))
       OR (source_group = 'TRANSITION_TREATMENT_ELECTRIC'
           AND (fuel_cost_kes IS NOT NULL
                OR fuel_unit_cost_kes_per_l IS NOT NULL
                OR fuel_amount_l IS NOT NULL))
)
SELECT CASE WHEN ROW_NUMBER() OVER (ORDER BY check_name) = 1
            THEN SYS_CONTEXT('USERENV', 'CON_NAME') END AS pdb_name,
       check_name, failures
FROM orphan_checks
ORDER BY check_name;

PROMPT === Expected missing-value counts ===
WITH missing_value_counts AS (
    SELECT source_group,
           COUNT(*) AS loaded_rows,
           SUM(CASE WHEN revenue_kes IS NULL THEN 1 ELSE 0 END) AS missing_revenue,
           SUM(CASE WHEN maintenance_kes IS NULL THEN 1 ELSE 0 END) AS missing_maintenance,
           SUM(CASE WHEN source_group = 'TRANSITION_TREATMENT_ELECTRIC'
                         AND battery_swap_cost_kes IS NULL THEN 1
                    WHEN source_group <> 'TRANSITION_TREATMENT_ELECTRIC'
                         AND fuel_cost_kes IS NULL THEN 1
                    ELSE 0 END) AS missing_energy_cost
    FROM daily_operations
    GROUP BY source_group
)
SELECT CASE WHEN ROW_NUMBER() OVER (ORDER BY source_group) = 1
            THEN SYS_CONTEXT('USERENV', 'CON_NAME') END AS pdb_name,
       source_group, loaded_rows, missing_revenue, missing_maintenance, missing_energy_cost
FROM missing_value_counts
ORDER BY source_group;

PROMPT === Constraint status: every constraint must be ENABLED and VALIDATED ===
WITH constraint_counts AS (
    SELECT constraint_type, status, validated, COUNT(*) AS constraints_count
    FROM user_constraints
    WHERE table_name IN ('RIDERS', 'SOURCE_GROUP', 'DAILY_OPERATIONS',
                         'MAINTENANCE_TYPE', 'MAINTENANCE_EVENTS', 'AUDIT_LOG')
    GROUP BY constraint_type, status, validated
)
SELECT CASE WHEN ROW_NUMBER() OVER (ORDER BY constraint_type, status, validated) = 1
            THEN SYS_CONTEXT('USERENV', 'CON_NAME') END AS pdb_name,
       constraint_type, status, validated, constraints_count
FROM constraint_counts
ORDER BY constraint_type;

PROMPT === JOIN, GROUP BY, subquery and view test ===
WITH group_performance AS (
    SELECT g.group_name,
           COUNT(*) AS daily_rows,
           COUNT(DISTINCT d.rider_id) AS riders,
           SUM(p.profit_kes) AS profit_on_complete_days_kes
    FROM daily_operations d
    JOIN source_group g ON g.group_code = d.source_group
    JOIN vw_daily_performance p ON p.daily_id = d.daily_id
    WHERE d.rider_id IN (SELECT rider_id FROM riders)
    GROUP BY g.group_name
)
SELECT CASE WHEN ROW_NUMBER() OVER (ORDER BY group_name) = 1
            THEN SYS_CONTEXT('USERENV', 'CON_NAME') END AS pdb_name,
       group_name, daily_rows, riders, profit_on_complete_days_kes
FROM group_performance
ORDER BY group_name;
