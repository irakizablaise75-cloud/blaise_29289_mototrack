-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Business question: How are riders segmented by profit per kilometre?

WITH rider_efficiency AS (
    SELECT r.rider_code,
           d.source_group,
           SUM(fn_calculate_daily_profit(d.daily_id)) /
           NULLIF(SUM(CASE
                        WHEN fn_calculate_daily_profit(d.daily_id) IS NOT NULL
                        THEN d.distance_km
                      END), 0) AS profit_per_km_kes
    FROM riders r
    JOIN daily_operations d ON d.rider_id = r.rider_id
    GROUP BY r.rider_code, d.source_group
)
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       rider_code,
       source_group,
       profit_per_km_kes,
       NTILE(4) OVER (
           PARTITION BY source_group
           ORDER BY profit_per_km_kes DESC NULLS LAST
       ) AS efficiency_quartile
FROM rider_efficiency
ORDER BY source_group, efficiency_quartile, profit_per_km_kes DESC;

-- Decision: the top quartile can be benchmarked for efficient operating behavior;
-- the bottom quartile can receive coaching or data-quality review.
