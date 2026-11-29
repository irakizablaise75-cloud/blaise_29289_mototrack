-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Business question: Is the number of financially complete rider-days growing or shrinking across operating days?

WITH daily_fleet AS (
    SELECT d.operating_date,
           COUNT(*) AS complete_days,
           SUM(fn_calculate_daily_profit(d.daily_id)) AS fleet_profit_kes
    FROM daily_operations d
    WHERE fn_calculate_daily_profit(d.daily_id) IS NOT NULL
    GROUP BY d.operating_date
)
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       operating_date,
       complete_days,
       LAG(complete_days) OVER (ORDER BY operating_date)
           AS previous_complete_days,
       complete_days - LAG(complete_days) OVER (ORDER BY operating_date)
           AS day_change,
       SUM(complete_days) OVER (
           ORDER BY operating_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_complete_days,
       fleet_profit_kes
FROM daily_fleet
ORDER BY operating_date;

-- Decision: a falling day change signals missing financial capture, while a
-- rising cumulative count shows that more complete data is available for comparison.
