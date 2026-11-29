-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Business question: Which riders rank highest by complete-day profit in each source group?

WITH rider_profit AS (
    SELECT r.rider_code,
           d.source_group,
           SUM(fn_calculate_daily_profit(d.daily_id)) AS profit_kes,
           RANK() OVER (
               PARTITION BY d.source_group
               ORDER BY SUM(fn_calculate_daily_profit(d.daily_id)) DESC NULLS LAST
           ) AS profit_rank
    FROM riders r
    JOIN daily_operations d ON d.rider_id = r.rider_id
    GROUP BY r.rider_code, d.source_group
)
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       rider_code, source_group, profit_kes, profit_rank
FROM rider_profit
WHERE profit_rank <= 10
ORDER BY source_group, profit_rank, rider_code;

-- Decision: managers can identify strong riders by study group and compare
-- them against the source-group median, not by raw revenue alone.
