-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Create reporting, summary and protected Phase IV views.
-- Run as BLAISE_ADMIN after 07_load_tables.sql.

SET DEFINE OFF;
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

DECLARE
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'I_29289_BLAISE_MOTOTRACK_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20034,
            'Connect to I_29289_BLAISE_MOTOTRACK_DB before creating views.');
    END IF;
END;
/

CREATE OR REPLACE VIEW vw_daily_performance AS
SELECT d.daily_id,
       r.rider_id,
       r.rider_code,
       g.group_code AS source_group,
       g.group_name,
       g.study_phase,
       g.powertrain,
       d.operating_date,
       d.distance_km,
       d.duration_min,
       d.idle_time_min,
       d.revenue_kes,
       d.maintenance_kes,
       d.fuel_cost_kes,
       d.fuel_unit_cost_kes_per_l,
       d.fuel_amount_l,
       d.battery_swap_cost_kes,
       d.kwh_charging,
       CASE g.powertrain
           WHEN 'Fuel' THEN d.fuel_cost_kes
           WHEN 'Electric' THEN d.battery_swap_cost_kes
       END AS energy_cost_kes,
       CASE
           WHEN d.maintenance_kes IS NOT NULL
            AND CASE g.powertrain
                    WHEN 'Fuel' THEN d.fuel_cost_kes
                    WHEN 'Electric' THEN d.battery_swap_cost_kes
                END IS NOT NULL
           THEN d.maintenance_kes
                + CASE g.powertrain
                      WHEN 'Fuel' THEN d.fuel_cost_kes
                      WHEN 'Electric' THEN d.battery_swap_cost_kes
                  END
       END AS total_cost_kes,
       CASE
           WHEN d.revenue_kes IS NOT NULL
            AND d.maintenance_kes IS NOT NULL
            AND CASE g.powertrain
                    WHEN 'Fuel' THEN d.fuel_cost_kes
                    WHEN 'Electric' THEN d.battery_swap_cost_kes
                END IS NOT NULL
           THEN d.revenue_kes - d.maintenance_kes
                - CASE g.powertrain
                      WHEN 'Fuel' THEN d.fuel_cost_kes
                      WHEN 'Electric' THEN d.battery_swap_cost_kes
                  END
       END AS profit_kes,
       CASE
           WHEN d.distance_km > 0
            AND d.revenue_kes IS NOT NULL
            AND d.maintenance_kes IS NOT NULL
            AND CASE g.powertrain
                    WHEN 'Fuel' THEN d.fuel_cost_kes
                    WHEN 'Electric' THEN d.battery_swap_cost_kes
                END IS NOT NULL
           THEN (
               d.revenue_kes - d.maintenance_kes
               - CASE g.powertrain
                     WHEN 'Fuel' THEN d.fuel_cost_kes
                     WHEN 'Electric' THEN d.battery_swap_cost_kes
                 END
           ) / d.distance_km
       END AS profit_per_km_kes
FROM daily_operations d
JOIN riders r ON r.rider_id = d.rider_id
JOIN source_group g ON g.group_code = d.source_group;

CREATE OR REPLACE VIEW vw_rider_summary AS
SELECT rider_id,
       rider_code,
       source_group,
       group_name,
       COUNT(*) AS active_days,
       SUM(CASE WHEN profit_kes IS NOT NULL THEN 1 ELSE 0 END)
           AS financially_complete_days,
       SUM(revenue_kes) AS total_revenue_kes,
       SUM(total_cost_kes) AS total_cost_kes,
       SUM(profit_kes) AS profit_on_complete_days_kes,
       AVG(profit_per_km_kes) AS average_profit_per_km_kes
FROM vw_daily_performance
GROUP BY rider_id, rider_code, source_group, group_name;

CREATE OR REPLACE VIEW vw_daily_totals AS
SELECT source_group,
       group_name,
       operating_date,
       COUNT(*) AS daily_rows,
       SUM(CASE WHEN profit_kes IS NOT NULL THEN 1 ELSE 0 END)
           AS financially_complete_days,
       SUM(distance_km) AS total_distance_km,
       SUM(revenue_kes) AS total_revenue_kes,
       SUM(total_cost_kes) AS total_cost_kes,
       SUM(profit_kes) AS total_profit_kes
FROM vw_daily_performance
GROUP BY source_group, group_name, operating_date
WITH READ ONLY;

CREATE OR REPLACE VIEW vw_maintenance_summary AS
SELECT r.rider_id,
       r.rider_code,
       COUNT(e.maintenance_event_id) AS event_count,
       SUM(e.amount_kes) AS total_event_cost_kes,
       MAX(e.maintenance_date) AS latest_maintenance_date
FROM riders r
LEFT JOIN maintenance_events e ON e.rider_id = r.rider_id
GROUP BY r.rider_id, r.rider_code
WITH READ ONLY;

PROMPT === Reporting view sample ===
SELECT rider_code, source_group, operating_date, revenue_kes,
       total_cost_kes, profit_kes
FROM vw_daily_performance
ORDER BY operating_date, rider_code
FETCH FIRST 10 ROWS ONLY;

PROMPT === Rider summary view sample ===
SELECT rider_code, source_group, active_days, financially_complete_days,
       profit_on_complete_days_kes
FROM vw_rider_summary
ORDER BY profit_on_complete_days_kes DESC NULLS LAST
FETCH FIRST 10 ROWS ONLY;

PROMPT === Read-only daily totals view sample ===
SELECT source_group, operating_date, daily_rows, total_revenue_kes,
       total_profit_kes
FROM vw_daily_totals
ORDER BY source_group, operating_date
FETCH FIRST 10 ROWS ONLY;

PROMPT === Read-only maintenance summary view sample ===
SELECT rider_code, event_count, total_event_cost_kes
FROM vw_maintenance_summary
ORDER BY rider_code
FETCH FIRST 10 ROWS ONLY;

PROMPT Phase IV reporting and read-only views created and queried.
