-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Query and verify allowed and denied Phase VI attempts.

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

SELECT
    attempted_user,
    attempted_at,
    table_name,
    operation_name,
    result,
    details
FROM mototrack_security_audit
ORDER BY attempted_at DESC;

SELECT result, COUNT(*) AS attempt_count
FROM mototrack_security_audit
GROUP BY result
ORDER BY result;

SELECT *
FROM mototrack_holidays
ORDER BY holiday_date;

SELECT test_name, expected, actual, outcome, pdb_name, logged_at
FROM mototrack_phase6_test_log
ORDER BY logged_at, test_name;

SELECT outcome, COUNT(*) AS test_count
FROM mototrack_phase6_test_log
GROUP BY outcome
ORDER BY outcome;

SELECT grantee, privilege, table_name, grantor
FROM user_tab_privs_made
WHERE table_name IN ('RIDERS', 'DAILY_OPERATIONS', 'MAINTENANCE_EVENTS',
                     'MOTOTRACK_SECURITY_AUDIT', 'MOTOTRACK_HOLIDAYS')
ORDER BY grantee, table_name, privilege;
