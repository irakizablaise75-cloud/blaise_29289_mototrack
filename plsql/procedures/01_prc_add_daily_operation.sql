-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Standalone daily-operation procedure delegating to the Phase V package.

CREATE OR REPLACE PROCEDURE prc_add_daily_operation (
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
BEGIN
    pkg_mototrack_phase5.prc_add_daily_operation(
        p_rider_code, p_source_group, p_operating_date,
        p_distance_km, p_duration_min, p_idle_time_min,
        p_revenue_kes, p_maintenance_kes, p_fuel_cost_kes,
        p_fuel_unit_cost_kes_per_l, p_fuel_amount_l,
        p_battery_swap_cost_kes, p_kwh_charging, p_daily_id);
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099,
            'Unable to execute daily-operation procedure: ' || SQLERRM);
END prc_add_daily_operation;
/
