-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Deterministic Phase VI tests for weekday, weekend, holiday, audit
-- logging, clear errors, SQL injection and date-dependent behavior.

SET SERVEROUTPUT ON;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

SELECT SYSDATE AS real_test_time,
       TO_CHAR(SYSDATE, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') AS real_day,
       fn_mototrack_is_restricted(DATE '2026-12-01') AS fixed_weekday_restricted,
       fn_mototrack_is_restricted(DATE '2026-12-05') AS fixed_weekend_restricted
FROM dual;

DECLARE
    v_weekday   CONSTANT DATE := DATE '2026-12-01';
    v_weekend   CONSTANT DATE := DATE '2026-12-05';
    v_suffix    CONSTANT VARCHAR2(30) :=
        TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF');
    v_rider_code VARCHAR2(50);
    v_rider_id   NUMBER;
    v_event_id   NUMBER;
    v_daily_id   NUMBER;
    v_group_code VARCHAR2(40);
    v_msg        VARCHAR2(400);
    v_ok         BOOLEAN;

    PROCEDURE log_result (
        p_test_name IN VARCHAR2,
        p_expected  IN VARCHAR2,
        p_actual    IN VARCHAR2,
        p_ok        IN BOOLEAN
    ) IS
    BEGIN
        prc_log_phase6_test_result(
            p_test_name, p_expected, p_actual,
            CASE WHEN p_ok THEN 'PASSED' ELSE 'FAILED' END);
        DBMS_OUTPUT.PUT_LINE(
            RPAD(p_test_name, 34) || ' expected=' || RPAD(p_expected, 12) ||
            ' actual=' || SUBSTR(p_actual, 1, 90));
    END log_result;

    PROCEDURE attempt_rider_insert (
        p_code          IN VARCHAR2,
        p_expected      IN VARCHAR2,
        p_test_name     IN VARCHAR2
    ) IS
    BEGIN
        SAVEPOINT phase6_attempt;
        BEGIN
            INSERT INTO riders (rider_code) VALUES (p_code);
            v_msg := 'ALLOWED';
        EXCEPTION
            WHEN OTHERS THEN
                v_msg := SQLERRM;
        END;
        ROLLBACK TO phase6_attempt;
        IF p_expected = 'ALLOWED' THEN
            v_ok := (v_msg = p_expected);
        ELSE
            v_ok := INSTR(v_msg, p_expected) > 0;
        END IF;
        log_result(p_test_name, p_expected, v_msg, v_ok);
    END attempt_rider_insert;
BEGIN
    pkg_mototrack_test_clock.clear_date;
    SAVEPOINT phase6_fixture_start;

    v_ok := (fn_mototrack_is_restricted(v_weekday) = 'Y');
    log_result('FUNCTION_WEEKDAY', 'Y',
               fn_mototrack_is_restricted(v_weekday), v_ok);

    v_ok := (fn_mototrack_is_restricted(v_weekend) = 'N');
    log_result('FUNCTION_WEEKEND', 'N',
               fn_mototrack_is_restricted(v_weekend), v_ok);

    v_msg := fn_is_rider_code_valid('RIDER'' OR ''1''=''1');
    v_ok := (v_msg = 'N');
    log_result('SQL_INJECTION', 'N', v_msg, v_ok);

    DELETE FROM mototrack_holidays
    WHERE TRUNC(holiday_date) IN (v_weekday, v_weekend);

    pkg_mototrack_test_clock.set_date(v_weekend);

    v_rider_code := 'PHASE6_FIXTURE_' || v_suffix;
    INSERT INTO riders (rider_code) VALUES (v_rider_code)
    RETURNING rider_id INTO v_rider_id;

    BEGIN
        SELECT group_code INTO v_group_code
        FROM source_group
        WHERE group_code = 'BASELINE_FUEL';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            SELECT MIN(group_code) INTO v_group_code FROM source_group;
    END;

    INSERT INTO maintenance_events (
        rider_id, maintenance_date, description, amount_kes
    ) VALUES (
        v_rider_id, v_weekday, 'Phase VI deterministic fixture', 0
    ) RETURNING maintenance_event_id INTO v_event_id;

    INSERT INTO daily_operations (
        rider_id, source_group, operating_date, distance_km,
        revenue_kes, maintenance_kes
    ) VALUES (
        v_rider_id, v_group_code, v_weekday, 0, 0, 0
    ) RETURNING daily_id INTO v_daily_id;

    pkg_mototrack_test_clock.set_date(v_weekday);

    attempt_rider_insert('PHASE6_WD_RIDER_' || v_suffix,
                         'ORA-20261', 'WEEKDAY_RIDERS_INSERT');

    SAVEPOINT phase6_attempt;
    BEGIN
        UPDATE riders SET rider_code = rider_code WHERE rider_id = v_rider_id;
        v_msg := 'ALLOWED';
    EXCEPTION
        WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    ROLLBACK TO phase6_attempt;
    v_ok := (v_msg LIKE '%ORA-20261%');
    log_result('WEEKDAY_RIDERS_UPDATE', 'ORA-20261', v_msg, v_ok);

    SAVEPOINT phase6_attempt;
    BEGIN
        DELETE FROM riders WHERE rider_id = v_rider_id;
        v_msg := 'ALLOWED';
    EXCEPTION
        WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    ROLLBACK TO phase6_attempt;
    v_ok := (v_msg LIKE '%ORA-20261%');
    log_result('WEEKDAY_RIDERS_DELETE', 'ORA-20261', v_msg, v_ok);

    SAVEPOINT phase6_attempt;
    BEGIN
        INSERT INTO maintenance_events (
            rider_id, maintenance_date, amount_kes
        ) VALUES (v_rider_id, v_weekday, 0);
        v_msg := 'ALLOWED';
    EXCEPTION
        WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    ROLLBACK TO phase6_attempt;
    v_ok := (v_msg LIKE '%ORA-20262%');
    log_result('WEEKDAY_MAINTENANCE_INSERT', 'ORA-20262', v_msg, v_ok);

    SAVEPOINT phase6_attempt;
    BEGIN
        UPDATE maintenance_events
        SET amount_kes = amount_kes
        WHERE maintenance_event_id = v_event_id;
        v_msg := 'ALLOWED';
    EXCEPTION
        WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    ROLLBACK TO phase6_attempt;
    v_ok := (v_msg LIKE '%ORA-20262%');
    log_result('WEEKDAY_MAINTENANCE_UPDATE', 'ORA-20262', v_msg, v_ok);

    SAVEPOINT phase6_attempt;
    BEGIN
        DELETE FROM maintenance_events
        WHERE maintenance_event_id = v_event_id;
        v_msg := 'ALLOWED';
    EXCEPTION
        WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    ROLLBACK TO phase6_attempt;
    v_ok := (v_msg LIKE '%ORA-20262%');
    log_result('WEEKDAY_MAINTENANCE_DELETE', 'ORA-20262', v_msg, v_ok);

    SAVEPOINT phase6_attempt;
    BEGIN
        INSERT INTO daily_operations (
            rider_id, source_group, operating_date, revenue_kes
        ) VALUES (v_rider_id, v_group_code, v_weekday, 0);
        v_msg := 'ALLOWED';
    EXCEPTION
        WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    ROLLBACK TO phase6_attempt;
    v_ok := (v_msg LIKE '%ORA-20263%');
    log_result('WEEKDAY_DAILY_INSERT', 'ORA-20263', v_msg, v_ok);

    SAVEPOINT phase6_attempt;
    BEGIN
        UPDATE daily_operations
        SET revenue_kes = revenue_kes
        WHERE daily_id = v_daily_id;
        v_msg := 'ALLOWED';
    EXCEPTION
        WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    ROLLBACK TO phase6_attempt;
    v_ok := (v_msg LIKE '%ORA-20263%');
    log_result('WEEKDAY_DAILY_UPDATE', 'ORA-20263', v_msg, v_ok);

    SAVEPOINT phase6_attempt;
    BEGIN
        DELETE FROM daily_operations WHERE daily_id = v_daily_id;
        v_msg := 'ALLOWED';
    EXCEPTION
        WHEN OTHERS THEN v_msg := SQLERRM;
    END;
    ROLLBACK TO phase6_attempt;
    v_ok := (v_msg LIKE '%ORA-20263%');
    log_result('WEEKDAY_DAILY_DELETE', 'ORA-20263', v_msg, v_ok);

    pkg_mototrack_test_clock.set_date(v_weekend);
    attempt_rider_insert('PHASE6_WEEKEND_RIDER_' || v_suffix,
                         'ALLOWED', 'WEEKEND_RIDERS_INSERT');

    pkg_mototrack_test_clock.set_date(v_weekday);
    SAVEPOINT phase6_holiday_start;
    INSERT INTO mototrack_holidays (holiday_date, description)
    VALUES (v_weekday, 'Phase VI deterministic holiday test');

    v_ok := (fn_mototrack_is_restricted(v_weekday) = 'Y');
    log_result('FUNCTION_HOLIDAY', 'Y',
               fn_mototrack_is_restricted(v_weekday), v_ok);

    attempt_rider_insert('PHASE6_HOLIDAY_RIDER_' || v_suffix,
                         'ORA-20261', 'HOLIDAY_RIDERS_INSERT');
    ROLLBACK TO phase6_holiday_start;

    pkg_mototrack_test_clock.clear_date;
    ROLLBACK TO phase6_fixture_start;

    SELECT COUNT(*) INTO v_rider_id
    FROM mototrack_phase6_test_log
    WHERE outcome = 'FAILED';
    DBMS_OUTPUT.PUT_LINE('Failed deterministic test checks: ' || v_rider_id);

EXCEPTION
    WHEN OTHERS THEN
        v_msg := SQLERRM;
        pkg_mototrack_test_clock.clear_date;
        prc_log_phase6_test_result(
            'UNEXPECTED_TEST_ERROR', 'no error', v_msg, 'FAILED');
        ROLLBACK TO phase6_fixture_start;
        RAISE;
END;
/

PROMPT Phase VI deterministic test results:
SELECT test_name, expected, actual, outcome, pdb_name, logged_at
FROM mototrack_phase6_test_log
ORDER BY logged_at, test_name;

PROMPT Phase VI security audit attempts:
SELECT attempted_user, attempted_at, table_name, operation_name,
       result, details
FROM mototrack_security_audit
ORDER BY attempted_at DESC
FETCH FIRST 40 ROWS ONLY;
