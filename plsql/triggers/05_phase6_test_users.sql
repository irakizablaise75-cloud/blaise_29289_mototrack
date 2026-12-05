-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Create a low-privilege user for the Phase VI access-control test.
-- Run as a DBA. The password is prompted and is not stored in this script.

ACCEPT blocked_password CHAR PROMPT 'Password for MOTOTRACK_BLOCKED_USER: '

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM dba_users
    WHERE username = 'MOTOTRACK_BLOCKED_USER';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE USER mototrack_blocked_user IDENTIFIED BY &blocked_password';
    END IF;

    EXECUTE IMMEDIATE 'GRANT CREATE SESSION TO mototrack_blocked_user';
END;
/

