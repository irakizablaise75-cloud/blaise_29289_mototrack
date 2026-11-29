-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Business question: What is the cumulative profit for a rider over operating days?

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       rider_code,
       source_group,
       operating_date,
       profit_kes,
       SUM(profit_kes) OVER (
           PARTITION BY rider_code, source_group
           ORDER BY operating_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_profit_kes
FROM (
    SELECT r.rider_code,
           d.source_group,
           d.operating_date,
           fn_calculate_daily_profit(d.daily_id) AS profit_kes
    FROM riders r
    JOIN daily_operations d ON d.rider_id = r.rider_id
)
WHERE rider_code = '579236'
  AND profit_kes IS NOT NULL
ORDER BY source_group, operating_date;

-- Decision: the cumulative trend shows when a rider moves from loss to profit
-- and helps management choose when to intervene or reward consistent performance.
