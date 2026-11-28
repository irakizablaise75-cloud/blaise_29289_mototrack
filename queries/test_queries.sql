-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase IV test queries using joins, GROUP BY, subqueries and views.
-- Run as BLAISE_ADMIN in I_29289_BLAISE_MOTOTRACK_DB after 04_views.sql.

SET SERVEROUTPUT ON;

PROMPT Current PDB (from SYS_CONTEXT):
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

PROMPT === MotoTrack Phase IV test queries ===
PROMPT === Join: rider and daily facts ===
SELECT r.rider_code, d.source_group, d.operating_date, d.distance_km, d.revenue_kes
FROM riders r
JOIN daily_operations d ON d.rider_id = r.rider_id
ORDER BY d.operating_date, r.rider_code
FETCH FIRST 20 ROWS ONLY;

PROMPT === GROUP BY: totals by study group ===
SELECT source_group,
       COUNT(*) AS daily_rows,
       SUM(distance_km) AS total_distance_km,
       SUM(revenue_kes) AS total_revenue_kes
FROM daily_operations
GROUP BY source_group
ORDER BY source_group;

PROMPT === Subquery: riders with above-average revenue days ===
SELECT rider_code, source_group, operating_date, revenue_kes
FROM vw_daily_performance
WHERE revenue_kes > (
    SELECT AVG(revenue_kes) FROM daily_operations WHERE revenue_kes IS NOT NULL
)
ORDER BY revenue_kes DESC
FETCH FIRST 20 ROWS ONLY;

PROMPT === View: rider summary ===
SELECT rider_code, source_group, active_days, financially_complete_days,
       profit_on_complete_days_kes
FROM vw_rider_summary
ORDER BY profit_on_complete_days_kes DESC
FETCH FIRST 20 ROWS ONLY;

PROMPT === View: daily totals for one group ===
SELECT *
FROM vw_daily_totals
WHERE source_group = 'BASELINE_FUEL'
ORDER BY operating_date
FETCH FIRST 20 ROWS ONLY;

PROMPT MotoTrack Phase IV test queries complete.
