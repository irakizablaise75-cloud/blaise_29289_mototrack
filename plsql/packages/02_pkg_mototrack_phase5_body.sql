-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase V package body implementation.

SET SERVEROUTPUT ON;

CREATE OR REPLACE PACKAGE BODY pkg_mototrack_phase5 AS

    FUNCTION fn_private_lookup_rider_id (
        p_rider_code IN riders.rider_code%TYPE)
        RETURN NUMBER IS
        v_rider_id riders.rider_id%TYPE;
        v_code     riders.rider_code%TYPE := TRIM(p_rider_code);
    BEGIN
        IF v_code IS NULL THEN
            RAISE e_rider_not_found;
        END IF;

        SELECT rider_id
        INTO v_rider_id
        FROM riders
        WHERE rider_code = v_code;

        RETURN v_rider_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_rider_not_found;
        WHEN e_rider_not_found THEN
            RAISE;
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to resolve rider code: ' || SQLERRM);
    END fn_private_lookup_rider_id;

    FUNCTION fn_private_source_exists (
        p_source_group IN daily_operations.source_group%TYPE)
        RETURN BOOLEAN IS
        v_count NUMBER;
    BEGIN
        IF p_source_group IS NULL THEN
            RETURN FALSE;
        END IF;

        SELECT COUNT(*)
        INTO v_count
        FROM source_group
        WHERE group_code = UPPER(TRIM(p_source_group));

        RETURN v_count = 1;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to validate source group: ' || SQLERRM);
    END fn_private_source_exists;

    PROCEDURE prc_add_daily_operation (
        p_rider_code              IN  riders.rider_code%TYPE,
        p_source_group            IN  daily_operations.source_group%TYPE,
        p_operating_date          IN  daily_operations.operating_date%TYPE,
        p_distance_km             IN  daily_operations.distance_km%TYPE,
        p_duration_min            IN  daily_operations.duration_min%TYPE,
        p_idle_time_min           IN  daily_operations.idle_time_min%TYPE,
        p_revenue_kes             IN  daily_operations.revenue_kes%TYPE,
        p_maintenance_kes         IN  daily_operations.maintenance_kes%TYPE,
        p_fuel_cost_kes           IN  daily_operations.fuel_cost_kes%TYPE,
        p_fuel_unit_cost_kes_per_l IN daily_operations.fuel_unit_cost_kes_per_l%TYPE,
        p_fuel_amount_l           IN  daily_operations.fuel_amount_l%TYPE,
        p_battery_swap_cost_kes   IN  daily_operations.battery_swap_cost_kes%TYPE,
        p_kwh_charging            IN  daily_operations.kwh_charging%TYPE,
        p_daily_id                OUT daily_operations.daily_id%TYPE) IS
        v_rider_id riders.rider_id%TYPE;
        v_group daily_operations.source_group%TYPE :=
            UPPER(TRIM(p_source_group));
    BEGIN
        IF p_operating_date IS NULL THEN
            RAISE_APPLICATION_ERROR(-20012,
                'Operating date is required.');
        END IF;
        IF NOT fn_private_source_exists(v_group) THEN
            RAISE e_invalid_source_group;
        END IF;
        IF p_revenue_kes IS NOT NULL AND p_revenue_kes < 0 THEN
            RAISE e_invalid_amount;
        END IF;
        IF p_maintenance_kes IS NOT NULL AND p_maintenance_kes < 0 THEN
            RAISE e_invalid_amount;
        END IF;

        v_rider_id := fn_private_lookup_rider_id(p_rider_code);

        INSERT INTO daily_operations (
            rider_id, source_group, operating_date, distance_km, duration_min,
            idle_time_min, revenue_kes, maintenance_kes, fuel_cost_kes,
            fuel_unit_cost_kes_per_l, fuel_amount_l, battery_swap_cost_kes,
            kwh_charging)
        VALUES (
            v_rider_id, v_group, p_operating_date, p_distance_km, p_duration_min,
            p_idle_time_min, p_revenue_kes, p_maintenance_kes, p_fuel_cost_kes,
            p_fuel_unit_cost_kes_per_l, p_fuel_amount_l,
            p_battery_swap_cost_kes, p_kwh_charging)
        RETURNING daily_id INTO p_daily_id;
    EXCEPTION
        WHEN e_rider_not_found THEN
            RAISE_APPLICATION_ERROR(-20013,
                'Rider code was not found.');
        WHEN e_invalid_source_group THEN
            RAISE_APPLICATION_ERROR(-20014,
                'Source group is invalid.');
        WHEN e_invalid_amount THEN
            RAISE_APPLICATION_ERROR(-20015,
                'Revenue and maintenance amounts must be zero or greater.');
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20016,
                'A daily operation already exists for this rider, source group and date.');
        WHEN VALUE_ERROR THEN
            RAISE_APPLICATION_ERROR(-20017,
                'One of the supplied values has an invalid data type or size.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to add daily operation: ' || SQLERRM);
    END prc_add_daily_operation;

    PROCEDURE prc_record_maintenance (
        p_rider_code       IN  riders.rider_code%TYPE,
        p_maintenance_date IN  maintenance_events.maintenance_date%TYPE,
        p_maintenance_type IN  maintenance_events.maintenance_type%TYPE,
        p_description      IN  maintenance_events.description%TYPE,
        p_amount_kes       IN  maintenance_events.amount_kes%TYPE,
        p_odometer_km      IN  maintenance_events.odometer_km%TYPE,
        p_event_id         OUT maintenance_events.maintenance_event_id%TYPE) IS
        v_rider_id riders.rider_id%TYPE;
        v_type_count NUMBER;
    BEGIN
        IF p_amount_kes IS NULL OR p_amount_kes < 0 THEN
            RAISE e_invalid_amount;
        END IF;
        IF p_maintenance_date IS NULL THEN
            RAISE_APPLICATION_ERROR(-20018,
                'Maintenance date is required.');
        END IF;

        v_rider_id := fn_private_lookup_rider_id(p_rider_code);

        IF p_maintenance_type IS NOT NULL THEN
            SELECT COUNT(*)
            INTO v_type_count
            FROM maintenance_type
            WHERE type_code = UPPER(TRIM(p_maintenance_type));
            IF v_type_count <> 1 THEN
                RAISE_APPLICATION_ERROR(-20019,
                    'Maintenance type is invalid.');
            END IF;
        END IF;

        INSERT INTO maintenance_events (
            rider_id, maintenance_date, maintenance_type, description,
            amount_kes, odometer_km)
        VALUES (
            v_rider_id, p_maintenance_date,
            CASE WHEN p_maintenance_type IS NULL
                 THEN NULL ELSE UPPER(TRIM(p_maintenance_type)) END,
            p_description, p_amount_kes, p_odometer_km)
        RETURNING maintenance_event_id INTO p_event_id;
    EXCEPTION
        WHEN e_rider_not_found THEN
            RAISE_APPLICATION_ERROR(-20013,
                'Rider code was not found.');
        WHEN e_invalid_amount THEN
            RAISE_APPLICATION_ERROR(-20020,
                'Maintenance amount must be zero or greater.');
        WHEN VALUE_ERROR THEN
            RAISE_APPLICATION_ERROR(-20017,
                'One of the supplied maintenance values has an invalid type or size.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to record maintenance: ' || SQLERRM);
    END prc_record_maintenance;

    PROCEDURE prc_update_daily_financials (
        p_daily_id        IN     daily_operations.daily_id%TYPE,
        p_revenue_kes     IN OUT daily_operations.revenue_kes%TYPE,
        p_maintenance_kes IN OUT daily_operations.maintenance_kes%TYPE,
        p_energy_cost     IN OUT NUMBER,
        p_status          OUT    VARCHAR2) IS
        v_powertrain source_group.powertrain%TYPE;
    BEGIN
        IF p_daily_id IS NULL THEN
            RAISE e_daily_not_found;
        END IF;
        IF p_revenue_kes IS NOT NULL AND p_revenue_kes < 0 THEN
            RAISE e_invalid_amount;
        END IF;
        IF p_maintenance_kes IS NOT NULL AND p_maintenance_kes < 0 THEN
            RAISE e_invalid_amount;
        END IF;
        IF p_energy_cost IS NOT NULL AND p_energy_cost < 0 THEN
            RAISE e_invalid_amount;
        END IF;

        SELECT sg.powertrain
        INTO v_powertrain
        FROM daily_operations d
        JOIN source_group sg ON sg.group_code = d.source_group
        WHERE d.daily_id = p_daily_id;

        UPDATE daily_operations
        SET revenue_kes = p_revenue_kes,
            maintenance_kes = p_maintenance_kes,
            fuel_cost_kes = CASE
                                WHEN UPPER(TRIM(v_powertrain)) = 'ELECTRIC'
                                THEN fuel_cost_kes ELSE p_energy_cost END,
            battery_swap_cost_kes = CASE
                                       WHEN UPPER(TRIM(v_powertrain)) = 'ELECTRIC'
                                       THEN p_energy_cost
                                       ELSE battery_swap_cost_kes END
        WHERE daily_id = p_daily_id;

        p_status := 'UPDATED';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20021,
                'Daily operation was not found.');
        WHEN e_invalid_amount THEN
            RAISE_APPLICATION_ERROR(-20022,
                'Revenue, maintenance and energy cost must be zero or greater.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to update daily financials: ' || SQLERRM);
    END prc_update_daily_financials;

    PROCEDURE prc_build_profit_snapshot (
        p_source_group IN  daily_operations.source_group%TYPE,
        p_snapshot_date IN DATE,
        p_rows_inserted OUT NUMBER) IS
        TYPE t_snapshot_row IS RECORD (
            rider_id     riders.rider_id%TYPE,
            source_group daily_operations.source_group%TYPE,
            profit_kes   NUMBER);
        TYPE t_snapshot_collection IS TABLE OF t_snapshot_row;
        v_rows t_snapshot_collection;
        v_group daily_operations.source_group%TYPE :=
            UPPER(TRIM(p_source_group));
    BEGIN
        IF p_snapshot_date IS NULL THEN
            RAISE_APPLICATION_ERROR(-20023,
                'Snapshot date is required.');
        END IF;
        IF NOT fn_private_source_exists(v_group) THEN
            RAISE e_invalid_source_group;
        END IF;

        DELETE FROM mototrack_profit_snapshot
        WHERE snapshot_date = p_snapshot_date
          AND source_group = v_group;

        SELECT d.rider_id,
               d.source_group,
               d.revenue_kes - d.maintenance_kes -
               CASE WHEN UPPER(TRIM(sg.powertrain)) = 'ELECTRIC'
                    THEN d.battery_swap_cost_kes
                    ELSE d.fuel_cost_kes
               END AS profit_kes
        BULK COLLECT INTO v_rows
        FROM daily_operations d
        JOIN source_group sg ON sg.group_code = d.source_group
        WHERE d.source_group = v_group
          AND d.operating_date = p_snapshot_date
          AND d.revenue_kes IS NOT NULL
          AND d.maintenance_kes IS NOT NULL
          AND ((UPPER(TRIM(sg.powertrain)) <> 'ELECTRIC'
                AND d.fuel_cost_kes IS NOT NULL)
               OR (UPPER(TRIM(sg.powertrain)) = 'ELECTRIC'
                   AND d.battery_swap_cost_kes IS NOT NULL));

        FORALL i IN 1..v_rows.COUNT
            INSERT INTO mototrack_profit_snapshot (
                snapshot_date, rider_id, source_group, profit_kes)
            VALUES (
                p_snapshot_date, v_rows(i).rider_id,
                v_rows(i).source_group, v_rows(i).profit_kes);

        p_rows_inserted := SQL%ROWCOUNT;
    EXCEPTION
        WHEN e_invalid_source_group THEN
            RAISE_APPLICATION_ERROR(-20014,
                'Source group is invalid.');
        WHEN e_snapshot_failed THEN
            RAISE_APPLICATION_ERROR(-20024,
                'Profit snapshot operation failed.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to build profit snapshot: ' || SQLERRM);
    END prc_build_profit_snapshot;

    FUNCTION fn_calculate_daily_profit (
        p_daily_id IN daily_operations.daily_id%TYPE)
        RETURN NUMBER IS
        v_profit NUMBER;
    BEGIN
        IF p_daily_id IS NULL THEN
            RAISE e_daily_not_found;
        END IF;

        SELECT CASE
                   WHEN d.revenue_kes IS NOT NULL
                    AND d.maintenance_kes IS NOT NULL
                    AND ((UPPER(TRIM(sg.powertrain)) <> 'ELECTRIC'
                          AND d.fuel_cost_kes IS NOT NULL)
                         OR (UPPER(TRIM(sg.powertrain)) = 'ELECTRIC'
                             AND d.battery_swap_cost_kes IS NOT NULL))
                   THEN d.revenue_kes - d.maintenance_kes -
                        CASE WHEN UPPER(TRIM(sg.powertrain)) = 'ELECTRIC'
                             THEN d.battery_swap_cost_kes
                             ELSE d.fuel_cost_kes
                        END
               END
        INTO v_profit
        FROM daily_operations d
        JOIN source_group sg ON sg.group_code = d.source_group
        WHERE d.daily_id = p_daily_id;

        RETURN v_profit;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20021,
                'Daily operation was not found.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to calculate daily profit: ' || SQLERRM);
    END fn_calculate_daily_profit;

    FUNCTION fn_calculate_rider_profit (
        p_rider_code IN riders.rider_code%TYPE)
        RETURN NUMBER IS
        v_rider_id riders.rider_id%TYPE;
        v_profit NUMBER;
    BEGIN
        v_rider_id := fn_private_lookup_rider_id(p_rider_code);

        SELECT SUM(
                   CASE
                       WHEN d.revenue_kes IS NOT NULL
                        AND d.maintenance_kes IS NOT NULL
                        AND ((UPPER(TRIM(sg.powertrain)) <> 'ELECTRIC'
                              AND d.fuel_cost_kes IS NOT NULL)
                             OR (UPPER(TRIM(sg.powertrain)) = 'ELECTRIC'
                                 AND d.battery_swap_cost_kes IS NOT NULL))
                       THEN d.revenue_kes - d.maintenance_kes -
                            CASE WHEN UPPER(TRIM(sg.powertrain)) = 'ELECTRIC'
                                 THEN d.battery_swap_cost_kes
                                 ELSE d.fuel_cost_kes
                            END
                   END)
        INTO v_profit
        FROM daily_operations d
        JOIN source_group sg ON sg.group_code = d.source_group
        WHERE d.rider_id = v_rider_id;

        RETURN NVL(v_profit, 0);
    EXCEPTION
        WHEN e_rider_not_found THEN
            RAISE_APPLICATION_ERROR(-20013,
                'Rider code was not found.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to calculate rider profit: ' || SQLERRM);
    END fn_calculate_rider_profit;

    FUNCTION fn_get_complete_day_count (
        p_rider_code IN riders.rider_code%TYPE)
        RETURN NUMBER IS
        v_rider_id riders.rider_id%TYPE;
        v_count NUMBER;
    BEGIN
        v_rider_id := fn_private_lookup_rider_id(p_rider_code);

        SELECT COUNT(*)
        INTO v_count
        FROM daily_operations d
        JOIN source_group sg ON sg.group_code = d.source_group
        WHERE d.rider_id = v_rider_id
          AND d.revenue_kes IS NOT NULL
          AND d.maintenance_kes IS NOT NULL
          AND ((UPPER(TRIM(sg.powertrain)) <> 'ELECTRIC'
                AND d.fuel_cost_kes IS NOT NULL)
               OR (UPPER(TRIM(sg.powertrain)) = 'ELECTRIC'
                   AND d.battery_swap_cost_kes IS NOT NULL));

        RETURN v_count;
    EXCEPTION
        WHEN e_rider_not_found THEN
            RAISE_APPLICATION_ERROR(-20013,
                'Rider code was not found.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to count complete days: ' || SQLERRM);
    END fn_get_complete_day_count;

    FUNCTION fn_is_rider_code_valid (
        p_rider_code IN riders.rider_code%TYPE)
        RETURN VARCHAR2 IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_count
        FROM riders
        WHERE rider_code = UPPER(TRIM(p_rider_code));

        RETURN CASE WHEN v_count = 1 THEN 'Y' ELSE 'N' END;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to validate rider code: ' || SQLERRM);
    END fn_is_rider_code_valid;

    FUNCTION fn_get_snapshot_total (
        p_rider_id     IN riders.rider_id%TYPE,
        p_source_group IN daily_operations.source_group%TYPE)
        RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        IF p_rider_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20025,
                'Rider ID is required.');
        END IF;
        IF NOT fn_private_source_exists(p_source_group) THEN
            RAISE e_invalid_source_group;
        END IF;

        SELECT NVL(SUM(profit_kes), 0)
        INTO v_total
        FROM mototrack_profit_snapshot
        WHERE rider_id = p_rider_id
          AND source_group = UPPER(TRIM(p_source_group));

        RETURN v_total;
    EXCEPTION
        WHEN e_invalid_source_group THEN
            RAISE_APPLICATION_ERROR(-20014,
                'Source group is invalid.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Unable to read snapshot total: ' || SQLERRM);
    END fn_get_snapshot_total;

END pkg_mototrack_phase5;
/
