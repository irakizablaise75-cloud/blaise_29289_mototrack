-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Business question: How did profit change from one recorded day to the next for each rider?

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       rider_code,
       source_group,
       operating_date,
       profit_kes,
       LAG(profit_kes) OVER (
           PARTITION BY rider_code, source_group
           ORDER BY operating_date
       ) AS previous_profit_kes,
       LEAD(profit_kes) OVER (
           PARTITION BY rider_code, source_group
           ORDER BY operating_date
       ) AS next_profit_kes
FROM (
    SELECT r.rider_code,
           d.source_group,
           d.operating_date,
           fn_calculate_daily_profit(d.daily_id) AS profit_kes
    FROM riders r
    JOIN daily_operations d ON d.rider_id = r.rider_id
)
WHERE rider_code = '579236'
ORDER BY source_group, operating_date;

-- Decision: large negative changes can trigger review of fuel, energy,
-- maintenance or missing financial values on the affected day.
