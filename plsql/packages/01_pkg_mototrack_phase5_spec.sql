-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase V package specification for MotoTrack procedures and functions.

SET SERVEROUTPUT ON;

CREATE OR REPLACE PACKAGE pkg_mototrack_phase5 AS

    e_rider_not_found       EXCEPTION;
    e_invalid_amount        EXCEPTION;
    e_invalid_source_group  EXCEPTION;
    e_daily_not_found       EXCEPTION;
    e_snapshot_failed       EXCEPTION;
    e_private_processing    EXCEPTION;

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
        p_daily_id                OUT daily_operations.daily_id%TYPE);

    PROCEDURE prc_record_maintenance (
        p_rider_code       IN  riders.rider_code%TYPE,
        p_maintenance_date IN  maintenance_events.maintenance_date%TYPE,
        p_maintenance_type IN  maintenance_events.maintenance_type%TYPE,
        p_description      IN  maintenance_events.description%TYPE,
        p_amount_kes       IN  maintenance_events.amount_kes%TYPE,
        p_odometer_km      IN  maintenance_events.odometer_km%TYPE,
        p_event_id         OUT maintenance_events.maintenance_event_id%TYPE);

    PROCEDURE prc_update_daily_financials (
        p_daily_id       IN     daily_operations.daily_id%TYPE,
        p_revenue_kes    IN OUT daily_operations.revenue_kes%TYPE,
        p_maintenance_kes IN OUT daily_operations.maintenance_kes%TYPE,
        p_energy_cost    IN OUT NUMBER,
        p_status         OUT    VARCHAR2);

    PROCEDURE prc_build_profit_snapshot (
        p_source_group   IN  daily_operations.source_group%TYPE,
        p_snapshot_date  IN  DATE,
        p_rows_inserted  OUT NUMBER);

    FUNCTION fn_calculate_daily_profit (
        p_daily_id IN daily_operations.daily_id%TYPE)
        RETURN NUMBER;

    FUNCTION fn_calculate_rider_profit (
        p_rider_code IN riders.rider_code%TYPE)
        RETURN NUMBER;

    FUNCTION fn_get_complete_day_count (
        p_rider_code IN riders.rider_code%TYPE)
        RETURN NUMBER;

    FUNCTION fn_is_rider_code_valid (
        p_rider_code IN riders.rider_code%TYPE)
        RETURN VARCHAR2;

    FUNCTION fn_get_snapshot_total (
        p_rider_id     IN riders.rider_id%TYPE,
        p_source_group IN daily_operations.source_group%TYPE)
        RETURN NUMBER;

END pkg_mototrack_phase5;
/
