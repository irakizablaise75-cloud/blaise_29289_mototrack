-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Least-privilege role definitions for MotoTrack Phase VI.
-- Run as an administrator if the roles do not already exist.

BEGIN
    EXECUTE IMMEDIATE 'CREATE ROLE mototrack_operator';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -1921 THEN
            RAISE;
        END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'CREATE ROLE mototrack_auditor';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -1921 THEN
            RAISE;
        END IF;
END;
/

GRANT SELECT ON riders TO mototrack_operator;
GRANT SELECT ON source_group TO mototrack_operator;
GRANT SELECT ON daily_operations TO mototrack_operator;
GRANT SELECT ON maintenance_type TO mototrack_operator;
GRANT SELECT ON maintenance_events TO mototrack_operator;
GRANT SELECT ON vw_daily_performance TO mototrack_operator;
GRANT INSERT, UPDATE, DELETE ON riders TO mototrack_operator;
GRANT INSERT, UPDATE, DELETE ON daily_operations TO mototrack_operator;
GRANT INSERT, UPDATE, DELETE ON maintenance_events TO mototrack_operator;
GRANT EXECUTE ON fn_mototrack_is_restricted TO mototrack_operator;

GRANT SELECT ON mototrack_security_audit TO mototrack_auditor;
GRANT SELECT ON mototrack_holidays TO mototrack_auditor;
