-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase IV reporting views (join, GROUP BY summary and protected read-only).
-- Run as BLAISE_ADMIN after 03_indexes.sql and the data load.

SET SERVEROUTPUT ON;

PROMPT Current PDB (from SYS_CONTEXT):
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

-- vw_daily_performance: joins riders to daily facts and derives cost, profit and per-km measures.
CREATE OR REPLACE VIEW vw_daily_performance AS
SELECT d.daily_id,
       r.rider_code,
       d.source_group,
       d.operating_date,
       d.distance_km,
       d.duration_min,
       d.idle_time_min,
       d.revenue_kes,
       d.fuel_cost_kes,
       d.fuel_unit_cost_kes_per_l,
       d.fuel_amount_l,
       d.battery_swap_cost_kes,
       d.kwh_charging,
       d.maintenance_kes,
       CASE
           WHEN d.maintenance_kes IS NOT NULL
            AND ((d.source_group IN ('BASELINE_FUEL', 'TRANSITION_CONTROL_FUEL')
                  AND d.fuel_cost_kes IS NOT NULL)
                 OR (d.source_group = 'TRANSITION_TREATMENT_ELECTRIC'
                     AND d.battery_swap_cost_kes IS NOT NULL))
           THEN d.maintenance_kes
                + CASE WHEN d.source_group = 'TRANSITION_TREATMENT_ELECTRIC'
                       THEN d.battery_swap_cost_kes
                       ELSE d.fuel_cost_kes
                  END
       END AS total_cost_kes,
       CASE
           WHEN d.revenue_kes IS NOT NULL
            AND d.maintenance_kes IS NOT NULL
            AND ((d.source_group IN ('BASELINE_FUEL', 'TRANSITION_CONTROL_FUEL')
                  AND d.fuel_cost_kes IS NOT NULL)
                 OR (d.source_group = 'TRANSITION_TREATMENT_ELECTRIC'
                     AND d.battery_swap_cost_kes IS NOT NULL))
           THEN d.revenue_kes - d.maintenance_kes
                - CASE WHEN d.source_group = 'TRANSITION_TREATMENT_ELECTRIC'
                       THEN d.battery_swap_cost_kes
                       ELSE d.fuel_cost_kes
                  END
       END AS profit_kes,
       CASE WHEN d.distance_km > 0
            THEN d.revenue_kes / d.distance_km END AS revenue_per_km_kes,
       CASE
           WHEN d.distance_km > 0
            AND d.maintenance_kes IS NOT NULL
            AND ((d.source_group IN ('BASELINE_FUEL', 'TRANSITION_CONTROL_FUEL')
                  AND d.fuel_cost_kes IS NOT NULL)
                 OR (d.source_group = 'TRANSITION_TREATMENT_ELECTRIC'
                     AND d.battery_swap_cost_kes IS NOT NULL))
           THEN (d.maintenance_kes
                 + CASE WHEN d.source_group = 'TRANSITION_TREATMENT_ELECTRIC'
                        THEN d.battery_swap_cost_kes
                        ELSE d.fuel_cost_kes
                   END) / d.distance_km
       END AS cost_per_km_kes
FROM daily_operations d
JOIN riders r ON r.rider_id = d.rider_id;

-- vw_rider_summary: GROUP BY view for per-rider and per-group performance totals.
CREATE OR REPLACE VIEW vw_rider_summary AS
SELECT r.rider_id,
       r.rider_code,
       d.source_group,
       COUNT(d.daily_id) AS active_days,
       COUNT(p.profit_kes) AS financially_complete_days,
       SUM(d.distance_km) AS total_distance_km,
       SUM(d.duration_min) AS total_duration_min,
       SUM(d.idle_time_min) AS total_idle_time_min,
       SUM(d.revenue_kes) AS reported_revenue_kes,
       SUM(d.fuel_cost_kes) AS reported_fuel_cost_kes,
       SUM(d.battery_swap_cost_kes) AS reported_battery_cost_kes,
       SUM(d.maintenance_kes) AS reported_maintenance_kes,
       SUM(p.total_cost_kes) AS total_cost_kes,
       SUM(p.profit_kes) AS profit_on_complete_days_kes,
       CASE WHEN SUM(CASE WHEN p.profit_kes IS NOT NULL THEN d.distance_km END) > 0
            THEN SUM(p.profit_kes)
                 / SUM(CASE WHEN p.profit_kes IS NOT NULL THEN d.distance_km END)
       END AS profit_per_km_kes
FROM riders r
JOIN daily_operations d ON d.rider_id = r.rider_id
JOIN vw_daily_performance p ON p.daily_id = d.daily_id
GROUP BY r.rider_id, r.rider_code, d.source_group;

-- vw_daily_totals: protected WITH READ ONLY view for safe daily group reporting.
CREATE OR REPLACE VIEW vw_daily_totals AS
SELECT d.operating_date,
       d.source_group,
       COUNT(DISTINCT d.rider_id) AS active_riders,
       COUNT(p.profit_kes) AS financially_complete_days,
       SUM(d.distance_km) AS total_distance_km,
       SUM(d.revenue_kes) AS reported_revenue_kes,
       SUM(d.fuel_cost_kes) AS reported_fuel_cost_kes,
       SUM(d.battery_swap_cost_kes) AS reported_battery_cost_kes,
       SUM(d.maintenance_kes) AS reported_maintenance_kes,
       SUM(p.total_cost_kes) AS total_cost_kes,
       SUM(p.profit_kes) AS profit_on_complete_days_kes
FROM daily_operations d
JOIN vw_daily_performance p ON p.daily_id = d.daily_id
GROUP BY d.operating_date, d.source_group
WITH READ ONLY;

-- vw_maintenance_summary: GROUP BY view for optional manually entered maintenance events.
CREATE OR REPLACE VIEW vw_maintenance_summary AS
SELECT r.rider_code,
       COUNT(m.maintenance_event_id) AS events,
       SUM(m.amount_kes) AS total_maintenance_kes,
       MAX(m.maintenance_date) AS last_event_date
FROM riders r
LEFT JOIN maintenance_events m ON m.rider_id = r.rider_id
GROUP BY r.rider_code
WITH READ ONLY;

PROMPT === vw_daily_performance sample ===
SELECT * FROM vw_daily_performance ORDER BY operating_date, rider_code FETCH FIRST 10 ROWS ONLY;

PROMPT === vw_rider_summary sample ===
SELECT rider_code, source_group, active_days, financially_complete_days,
       profit_on_complete_days_kes, profit_per_km_kes
FROM vw_rider_summary
ORDER BY profit_on_complete_days_kes DESC FETCH FIRST 10 ROWS ONLY;

PROMPT === vw_daily_totals sample ===
SELECT * FROM vw_daily_totals ORDER BY operating_date, source_group FETCH FIRST 10 ROWS ONLY;

PROMPT === vw_maintenance_summary count ===
SELECT COUNT(*) AS rider_rows FROM vw_maintenance_summary;

SELECT view_name, read_only
FROM user_views
WHERE view_name LIKE 'VW_%'
ORDER BY view_name;

PROMPT MotoTrack views created and queried.
