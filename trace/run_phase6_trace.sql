-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Run two transactions for SQL Trace comparison.

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

ALTER SESSION SET TIMED_STATISTICS = TRUE;

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'PHASE6_ALLOWED';
ALTER SESSION SET SQL_TRACE = TRUE;

SELECT COUNT(*) FROM daily_operations;
SELECT rider_id, SUM(revenue_kes), SUM(maintenance_kes)
FROM daily_operations
WHERE revenue_kes IS NOT NULL
GROUP BY rider_id;

ALTER SESSION SET SQL_TRACE = FALSE;

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'PHASE6_FILTERED';
ALTER SESSION SET SQL_TRACE = TRUE;

SELECT /*+ INDEX(daily_operations) */ COUNT(*)
FROM daily_operations
WHERE operating_date >= DATE '2023-01-01';
SELECT /*+ INDEX(daily_operations) */ rider_id, SUM(revenue_kes)
FROM daily_operations
WHERE source_group = 'TRANSITION_CONTROL_FUEL'
GROUP BY rider_id;

ALTER SESSION SET SQL_TRACE = FALSE;
