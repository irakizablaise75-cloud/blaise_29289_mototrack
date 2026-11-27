-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase IV cleaning of raw text staging data with a count for every step.
-- Run as BLAISE_ADMIN after 05_staging_load.sql and before 07_load_tables.sql.

SET SERVEROUTPUT ON;

PROMPT Current PDB (from SYS_CONTEXT):
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

PROMPT === Cleaning staging data and recording affected rows ===
DECLARE
    v_count NUMBER;
BEGIN
    UPDATE stg_daily_baseline_fuel
       SET rider_code = TRIM(rider_code), operating_date = TRIM(operating_date),
           distance_km = TRIM(distance_km), duration_min = TRIM(duration_min),
           idle_time_min = TRIM(idle_time_min), revenue_kes = TRIM(revenue_kes),
           maintenance_kes = TRIM(maintenance_kes), fuel_cost_kes = TRIM(fuel_cost_kes),
           fuel_unit_cost_kes_per_l = TRIM(fuel_unit_cost_kes_per_l),
           fuel_amount_l = TRIM(fuel_amount_l)
     WHERE rider_code <> TRIM(rider_code) OR operating_date <> TRIM(operating_date)
        OR distance_km <> TRIM(distance_km) OR duration_min <> TRIM(duration_min)
        OR idle_time_min <> TRIM(idle_time_min) OR revenue_kes <> TRIM(revenue_kes)
        OR maintenance_kes <> TRIM(maintenance_kes) OR fuel_cost_kes <> TRIM(fuel_cost_kes)
        OR fuel_unit_cost_kes_per_l <> TRIM(fuel_unit_cost_kes_per_l)
        OR fuel_amount_l <> TRIM(fuel_amount_l);
    DBMS_OUTPUT.PUT_LINE('BASELINE_FUEL rows trimmed: ' || SQL%ROWCOUNT);

    UPDATE stg_daily_baseline_fuel
       SET rider_code = UPPER(rider_code)
     WHERE rider_code IS NOT NULL AND rider_code <> UPPER(rider_code);
    DBMS_OUTPUT.PUT_LINE('BASELINE_FUEL rider-code variants merged: ' || SQL%ROWCOUNT);

    UPDATE stg_daily_baseline_fuel
       SET distance_km = CASE WHEN TRIM(distance_km) IS NULL THEN NULL ELSE distance_km END,
           duration_min = CASE WHEN TRIM(duration_min) IS NULL THEN NULL ELSE duration_min END,
           idle_time_min = CASE WHEN TRIM(idle_time_min) IS NULL THEN NULL ELSE idle_time_min END,
           revenue_kes = CASE WHEN TRIM(revenue_kes) IS NULL THEN NULL ELSE revenue_kes END,
           maintenance_kes = CASE WHEN TRIM(maintenance_kes) IS NULL THEN NULL ELSE maintenance_kes END,
           fuel_cost_kes = CASE WHEN TRIM(fuel_cost_kes) IS NULL THEN NULL ELSE fuel_cost_kes END,
           fuel_unit_cost_kes_per_l = CASE WHEN TRIM(fuel_unit_cost_kes_per_l) IS NULL THEN NULL ELSE fuel_unit_cost_kes_per_l END,
           fuel_amount_l = CASE WHEN TRIM(fuel_amount_l) IS NULL THEN NULL ELSE fuel_amount_l END
     WHERE distance_km IS NOT NULL AND TRIM(distance_km) IS NULL
        OR duration_min IS NOT NULL AND TRIM(duration_min) IS NULL
        OR idle_time_min IS NOT NULL AND TRIM(idle_time_min) IS NULL
        OR revenue_kes IS NOT NULL AND TRIM(revenue_kes) IS NULL
        OR maintenance_kes IS NOT NULL AND TRIM(maintenance_kes) IS NULL
        OR fuel_cost_kes IS NOT NULL AND TRIM(fuel_cost_kes) IS NULL
        OR fuel_unit_cost_kes_per_l IS NOT NULL AND TRIM(fuel_unit_cost_kes_per_l) IS NULL
        OR fuel_amount_l IS NOT NULL AND TRIM(fuel_amount_l) IS NULL;
    DBMS_OUTPUT.PUT_LINE('BASELINE_FUEL blank values set to NULL: ' || SQL%ROWCOUNT);

    DELETE FROM stg_daily_baseline_fuel
     WHERE rider_code IS NULL OR TRIM(rider_code) IS NULL
        OR operating_date IS NULL OR TRIM(operating_date) IS NULL;
    DBMS_OUTPUT.PUT_LINE('BASELINE_FUEL rows without rider/date removed: ' || SQL%ROWCOUNT);

    DELETE FROM stg_daily_baseline_fuel
     WHERE ROWID IN (
         SELECT rid FROM (
             SELECT ROWID rid,
                    ROW_NUMBER() OVER (PARTITION BY rider_code, operating_date, distance_km,
                        duration_min, idle_time_min, revenue_kes, maintenance_kes,
                        fuel_cost_kes, fuel_unit_cost_kes_per_l, fuel_amount_l
                        ORDER BY ROWID) rn
             FROM stg_daily_baseline_fuel
         ) WHERE rn > 1);
    DBMS_OUTPUT.PUT_LINE('BASELINE_FUEL exact duplicate rows removed: ' || SQL%ROWCOUNT);

    SELECT COUNT(*) INTO v_count FROM stg_daily_baseline_fuel
     WHERE operating_date IS NOT NULL
       AND NOT REGEXP_LIKE(operating_date, '^[0-9]{4}-[0-9]{2}-[0-9]{2}$');
    DBMS_OUTPUT.PUT_LINE('BASELINE_FUEL invalid date formats: ' || v_count);

    SELECT COUNT(*) INTO v_count FROM stg_daily_baseline_fuel
     WHERE (distance_km IS NOT NULL AND NOT REGEXP_LIKE(distance_km, '^[0-9]+([.][0-9]+)?$'))
        OR (duration_min IS NOT NULL AND NOT REGEXP_LIKE(duration_min, '^[0-9]+([.][0-9]+)?$'))
        OR (idle_time_min IS NOT NULL AND NOT REGEXP_LIKE(idle_time_min, '^[0-9]+([.][0-9]+)?$'))
        OR (revenue_kes IS NOT NULL AND NOT REGEXP_LIKE(revenue_kes, '^[0-9]+([.][0-9]+)?$'))
        OR (maintenance_kes IS NOT NULL AND NOT REGEXP_LIKE(maintenance_kes, '^[0-9]+([.][0-9]+)?$'))
        OR (fuel_cost_kes IS NOT NULL AND NOT REGEXP_LIKE(fuel_cost_kes, '^[0-9]+([.][0-9]+)?$'))
        OR (fuel_unit_cost_kes_per_l IS NOT NULL AND NOT REGEXP_LIKE(fuel_unit_cost_kes_per_l, '^[0-9]+([.][0-9]+)?$'))
        OR (fuel_amount_l IS NOT NULL AND NOT REGEXP_LIKE(fuel_amount_l, '^[0-9]+([.][0-9]+)?$'));
    DBMS_OUTPUT.PUT_LINE('BASELINE_FUEL non-numeric measures: ' || v_count);

    UPDATE stg_daily_transition_fuel
       SET rider_code = TRIM(rider_code), operating_date = TRIM(operating_date),
           distance_km = TRIM(distance_km), duration_min = TRIM(duration_min),
           idle_time_min = TRIM(idle_time_min), revenue_kes = TRIM(revenue_kes),
           maintenance_kes = TRIM(maintenance_kes), fuel_cost_kes = TRIM(fuel_cost_kes),
           fuel_unit_cost_kes_per_l = TRIM(fuel_unit_cost_kes_per_l),
           fuel_amount_l = TRIM(fuel_amount_l)
     WHERE rider_code <> TRIM(rider_code) OR operating_date <> TRIM(operating_date)
        OR distance_km <> TRIM(distance_km) OR duration_min <> TRIM(duration_min)
        OR idle_time_min <> TRIM(idle_time_min) OR revenue_kes <> TRIM(revenue_kes)
        OR maintenance_kes <> TRIM(maintenance_kes) OR fuel_cost_kes <> TRIM(fuel_cost_kes)
        OR fuel_unit_cost_kes_per_l <> TRIM(fuel_unit_cost_kes_per_l)
        OR fuel_amount_l <> TRIM(fuel_amount_l);
    DBMS_OUTPUT.PUT_LINE('TRANSITION_CONTROL_FUEL rows trimmed: ' || SQL%ROWCOUNT);

    UPDATE stg_daily_transition_fuel
       SET rider_code = UPPER(rider_code)
     WHERE rider_code IS NOT NULL AND rider_code <> UPPER(rider_code);
    DBMS_OUTPUT.PUT_LINE('TRANSITION_CONTROL_FUEL rider-code variants merged: ' || SQL%ROWCOUNT);

    UPDATE stg_daily_transition_fuel
       SET distance_km = CASE WHEN TRIM(distance_km) IS NULL THEN NULL ELSE distance_km END,
           duration_min = CASE WHEN TRIM(duration_min) IS NULL THEN NULL ELSE duration_min END,
           idle_time_min = CASE WHEN TRIM(idle_time_min) IS NULL THEN NULL ELSE idle_time_min END,
           revenue_kes = CASE WHEN TRIM(revenue_kes) IS NULL THEN NULL ELSE revenue_kes END,
           maintenance_kes = CASE WHEN TRIM(maintenance_kes) IS NULL THEN NULL ELSE maintenance_kes END,
           fuel_cost_kes = CASE WHEN TRIM(fuel_cost_kes) IS NULL THEN NULL ELSE fuel_cost_kes END,
           fuel_unit_cost_kes_per_l = CASE WHEN TRIM(fuel_unit_cost_kes_per_l) IS NULL THEN NULL ELSE fuel_unit_cost_kes_per_l END,
           fuel_amount_l = CASE WHEN TRIM(fuel_amount_l) IS NULL THEN NULL ELSE fuel_amount_l END
     WHERE distance_km IS NOT NULL AND TRIM(distance_km) IS NULL
        OR duration_min IS NOT NULL AND TRIM(duration_min) IS NULL
        OR idle_time_min IS NOT NULL AND TRIM(idle_time_min) IS NULL
        OR revenue_kes IS NOT NULL AND TRIM(revenue_kes) IS NULL
        OR maintenance_kes IS NOT NULL AND TRIM(maintenance_kes) IS NULL
        OR fuel_cost_kes IS NOT NULL AND TRIM(fuel_cost_kes) IS NULL
        OR fuel_unit_cost_kes_per_l IS NOT NULL AND TRIM(fuel_unit_cost_kes_per_l) IS NULL
        OR fuel_amount_l IS NOT NULL AND TRIM(fuel_amount_l) IS NULL;
    DBMS_OUTPUT.PUT_LINE('TRANSITION_CONTROL_FUEL blank values set to NULL: ' || SQL%ROWCOUNT);

    DELETE FROM stg_daily_transition_fuel
     WHERE rider_code IS NULL OR TRIM(rider_code) IS NULL
        OR operating_date IS NULL OR TRIM(operating_date) IS NULL;
    DBMS_OUTPUT.PUT_LINE('TRANSITION_CONTROL_FUEL rows without rider/date removed: ' || SQL%ROWCOUNT);

    DELETE FROM stg_daily_transition_fuel
     WHERE ROWID IN (
         SELECT rid FROM (
             SELECT ROWID rid,
                    ROW_NUMBER() OVER (PARTITION BY rider_code, operating_date, distance_km,
                        duration_min, idle_time_min, revenue_kes, maintenance_kes,
                        fuel_cost_kes, fuel_unit_cost_kes_per_l, fuel_amount_l
                        ORDER BY ROWID) rn
             FROM stg_daily_transition_fuel
         ) WHERE rn > 1);
    DBMS_OUTPUT.PUT_LINE('TRANSITION_CONTROL_FUEL exact duplicate rows removed: ' || SQL%ROWCOUNT);

    SELECT COUNT(*) INTO v_count FROM stg_daily_transition_fuel
     WHERE operating_date IS NOT NULL
       AND NOT REGEXP_LIKE(operating_date, '^[0-9]{4}-[0-9]{2}-[0-9]{2}$');
    DBMS_OUTPUT.PUT_LINE('TRANSITION_CONTROL_FUEL invalid date formats: ' || v_count);

    SELECT COUNT(*) INTO v_count FROM stg_daily_transition_fuel
     WHERE (distance_km IS NOT NULL AND NOT REGEXP_LIKE(distance_km, '^[0-9]+([.][0-9]+)?$'))
        OR (duration_min IS NOT NULL AND NOT REGEXP_LIKE(duration_min, '^[0-9]+([.][0-9]+)?$'))
        OR (idle_time_min IS NOT NULL AND NOT REGEXP_LIKE(idle_time_min, '^[0-9]+([.][0-9]+)?$'))
        OR (revenue_kes IS NOT NULL AND NOT REGEXP_LIKE(revenue_kes, '^[0-9]+([.][0-9]+)?$'))
        OR (maintenance_kes IS NOT NULL AND NOT REGEXP_LIKE(maintenance_kes, '^[0-9]+([.][0-9]+)?$'))
        OR (fuel_cost_kes IS NOT NULL AND NOT REGEXP_LIKE(fuel_cost_kes, '^[0-9]+([.][0-9]+)?$'))
        OR (fuel_unit_cost_kes_per_l IS NOT NULL AND NOT REGEXP_LIKE(fuel_unit_cost_kes_per_l, '^[0-9]+([.][0-9]+)?$'))
        OR (fuel_amount_l IS NOT NULL AND NOT REGEXP_LIKE(fuel_amount_l, '^[0-9]+([.][0-9]+)?$'));
    DBMS_OUTPUT.PUT_LINE('TRANSITION_CONTROL_FUEL non-numeric measures: ' || v_count);

    UPDATE stg_daily_transition_electric
       SET rider_code = TRIM(rider_code), operating_date = TRIM(operating_date),
           distance_km = TRIM(distance_km), duration_min = TRIM(duration_min),
           idle_time_min = TRIM(idle_time_min), revenue_kes = TRIM(revenue_kes),
           maintenance_kes = TRIM(maintenance_kes),
           battery_swap_cost_kes = TRIM(battery_swap_cost_kes),
           kwh_charging = TRIM(kwh_charging)
     WHERE rider_code <> TRIM(rider_code) OR operating_date <> TRIM(operating_date)
        OR distance_km <> TRIM(distance_km) OR duration_min <> TRIM(duration_min)
        OR idle_time_min <> TRIM(idle_time_min) OR revenue_kes <> TRIM(revenue_kes)
        OR maintenance_kes <> TRIM(maintenance_kes)
        OR battery_swap_cost_kes <> TRIM(battery_swap_cost_kes)
        OR kwh_charging <> TRIM(kwh_charging);
    DBMS_OUTPUT.PUT_LINE('TRANSITION_ELECTRIC rows trimmed: ' || SQL%ROWCOUNT);

    UPDATE stg_daily_transition_electric
       SET rider_code = UPPER(rider_code)
     WHERE rider_code IS NOT NULL AND rider_code <> UPPER(rider_code);
    DBMS_OUTPUT.PUT_LINE('TRANSITION_ELECTRIC rider-code variants merged: ' || SQL%ROWCOUNT);

    UPDATE stg_daily_transition_electric
       SET distance_km = CASE WHEN TRIM(distance_km) IS NULL THEN NULL ELSE distance_km END,
           duration_min = CASE WHEN TRIM(duration_min) IS NULL THEN NULL ELSE duration_min END,
           idle_time_min = CASE WHEN TRIM(idle_time_min) IS NULL THEN NULL ELSE idle_time_min END,
           revenue_kes = CASE WHEN TRIM(revenue_kes) IS NULL THEN NULL ELSE revenue_kes END,
           maintenance_kes = CASE WHEN TRIM(maintenance_kes) IS NULL THEN NULL ELSE maintenance_kes END,
           battery_swap_cost_kes = CASE WHEN TRIM(battery_swap_cost_kes) IS NULL THEN NULL ELSE battery_swap_cost_kes END,
           kwh_charging = CASE WHEN TRIM(kwh_charging) IS NULL THEN NULL ELSE kwh_charging END
     WHERE distance_km IS NOT NULL AND TRIM(distance_km) IS NULL
        OR duration_min IS NOT NULL AND TRIM(duration_min) IS NULL
        OR idle_time_min IS NOT NULL AND TRIM(idle_time_min) IS NULL
        OR revenue_kes IS NOT NULL AND TRIM(revenue_kes) IS NULL
        OR maintenance_kes IS NOT NULL AND TRIM(maintenance_kes) IS NULL
        OR battery_swap_cost_kes IS NOT NULL AND TRIM(battery_swap_cost_kes) IS NULL
        OR kwh_charging IS NOT NULL AND TRIM(kwh_charging) IS NULL;
    DBMS_OUTPUT.PUT_LINE('TRANSITION_ELECTRIC blank values set to NULL: ' || SQL%ROWCOUNT);

    DELETE FROM stg_daily_transition_electric
     WHERE rider_code IS NULL OR TRIM(rider_code) IS NULL
        OR operating_date IS NULL OR TRIM(operating_date) IS NULL;
    DBMS_OUTPUT.PUT_LINE('TRANSITION_ELECTRIC rows without rider/date removed: ' || SQL%ROWCOUNT);

    DELETE FROM stg_daily_transition_electric
     WHERE ROWID IN (
         SELECT rid FROM (
             SELECT ROWID rid,
                    ROW_NUMBER() OVER (PARTITION BY rider_code, operating_date, distance_km,
                        duration_min, idle_time_min, revenue_kes, maintenance_kes,
                        battery_swap_cost_kes, kwh_charging
                        ORDER BY ROWID) rn
             FROM stg_daily_transition_electric
         ) WHERE rn > 1);
    DBMS_OUTPUT.PUT_LINE('TRANSITION_ELECTRIC exact duplicate rows removed: ' || SQL%ROWCOUNT);

    SELECT COUNT(*) INTO v_count FROM stg_daily_transition_electric
     WHERE operating_date IS NOT NULL
       AND NOT REGEXP_LIKE(operating_date, '^[0-9]{4}-[0-9]{2}-[0-9]{2}$');
    DBMS_OUTPUT.PUT_LINE('TRANSITION_ELECTRIC invalid date formats: ' || v_count);

    SELECT COUNT(*) INTO v_count FROM stg_daily_transition_electric
     WHERE (distance_km IS NOT NULL AND NOT REGEXP_LIKE(distance_km, '^[0-9]+([.][0-9]+)?$'))
        OR (duration_min IS NOT NULL AND NOT REGEXP_LIKE(duration_min, '^[0-9]+([.][0-9]+)?$'))
        OR (idle_time_min IS NOT NULL AND NOT REGEXP_LIKE(idle_time_min, '^[0-9]+([.][0-9]+)?$'))
        OR (revenue_kes IS NOT NULL AND NOT REGEXP_LIKE(revenue_kes, '^[0-9]+([.][0-9]+)?$'))
        OR (maintenance_kes IS NOT NULL AND NOT REGEXP_LIKE(maintenance_kes, '^[0-9]+([.][0-9]+)?$'))
        OR (battery_swap_cost_kes IS NOT NULL AND NOT REGEXP_LIKE(battery_swap_cost_kes, '^[0-9]+([.][0-9]+)?$'))
        OR (kwh_charging IS NOT NULL AND NOT REGEXP_LIKE(kwh_charging, '^[0-9]+([.][0-9]+)?$'));
    DBMS_OUTPUT.PUT_LINE('TRANSITION_ELECTRIC non-numeric measures: ' || v_count);

    COMMIT;
END;
/

PROMPT === Staging row counts after cleaning ===
SELECT 'BASELINE_FUEL' AS source_group, 1480 AS expected_rows,
       (SELECT COUNT(*) FROM stg_daily_baseline_fuel) AS staging_rows
FROM dual
UNION ALL
SELECT 'TRANSITION_CONTROL_FUEL', 1150,
       (SELECT COUNT(*) FROM stg_daily_transition_fuel) FROM dual
UNION ALL
SELECT 'TRANSITION_TREATMENT_ELECTRIC', 88,
       (SELECT COUNT(*) FROM stg_daily_transition_electric) FROM dual;

PROMPT MotoTrack staging data cleaned.
