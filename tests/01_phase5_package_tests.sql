-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Normal, edge, invalid and rollback tests for Phase V.

SET SERVEROUTPUT ON;
SET DEFINE OFF;

DELETE FROM mototrack_phase5_test_log;
COMMIT;

-- 1. Normal transaction: add, maintain, update, snapshot and use every function.
DECLARE
    v_rider_id   riders.rider_id%TYPE;
    v_daily_id   daily_operations.daily_id%TYPE;
    v_event_id   maintenance_events.maintenance_event_id%TYPE;
    v_revenue    daily_operations.revenue_kes%TYPE := 5000;
    v_maintenance daily_operations.maintenance_kes%TYPE := 300;
    v_energy     NUMBER := 800;
    v_status     VARCHAR2(20);
    v_rows       NUMBER;
    v_count      NUMBER;
    v_profit     NUMBER;
    v_rider_profit NUMBER;
    v_snapshot   NUMBER;
    v_valid      VARCHAR2(1);
    v_before     NUMBER;
    v_after      NUMBER;

    PROCEDURE log_result (
        p_test_name IN mototrack_phase5_test_log.test_name%TYPE,
        p_expected  IN mototrack_phase5_test_log.expected%TYPE,
        p_actual    IN mototrack_phase5_test_log.actual%TYPE,
        p_passed    IN mototrack_phase5_test_log.passed%TYPE) IS
    BEGIN
        INSERT INTO mototrack_phase5_test_log(test_name, expected, actual, passed)
        VALUES (p_test_name, p_expected, p_actual, p_passed);
    END log_result;
BEGIN
    SAVEPOINT phase5_normal_start;

    INSERT INTO riders (rider_code)
    VALUES ('PHASE5_TEST_29289')
    RETURNING rider_id INTO v_rider_id;

    prc_add_daily_operation(
        'PHASE5_TEST_29289', 'BASELINE_FUEL', DATE '2023-12-31',
        50, 180, 20, 5000, 300, 800, 180, 4.444,
        NULL, NULL, v_daily_id);

    prc_record_maintenance(
        'PHASE5_TEST_29289', DATE '2023-12-31', 'TYRE',
        'Phase 5 normal test', 300, 5000, v_event_id);

    prc_update_daily_financials(
        v_daily_id, v_revenue, v_maintenance, v_energy, v_status);

    v_profit := fn_calculate_daily_profit(v_daily_id);
    v_rider_profit := fn_calculate_rider_profit('PHASE5_TEST_29289');
    v_count := fn_get_complete_day_count('PHASE5_TEST_29289');
    v_valid := fn_is_rider_code_valid('PHASE5_TEST_29289');

    prc_build_profit_snapshot(
        'BASELINE_FUEL', DATE '2023-12-31', v_rows);
    v_snapshot := fn_get_snapshot_total(v_rider_id, 'BASELINE_FUEL');

    SELECT COUNT(*)
    INTO v_before
    FROM riders
    WHERE rider_code = 'PHASE5_TEST_29289';

    ROLLBACK TO phase5_normal_start;

    SELECT COUNT(*)
    INTO v_after
    FROM riders
    WHERE rider_code = 'PHASE5_TEST_29289';

    log_result(
        'NORMAL_PROCEDURES_AND_FUNCTIONS',
        'rider/day/event added; update=UPDATED; profit=3900; count=1; valid=Y',
        'rider_id=' || v_rider_id
          || '; daily_id=' || v_daily_id
          || '; event_id=' || v_event_id
          || '; status=' || v_status
          || '; complete_count=' || v_count
          || '; profit=' || v_profit
          || '; rider_profit=' || v_rider_profit
          || '; snapshot=' || v_snapshot
          || '; valid=' || v_valid,
        CASE WHEN v_status = 'UPDATED'
                  AND v_count = 1
                  AND v_valid = 'Y'
                  AND v_profit = 3900
                  AND v_rider_profit = 3900
                  AND v_snapshot = 3900
             THEN 'Y' ELSE 'N' END);

    log_result(
        'ROLLBACK_TEST_NORMAL_TRANSACTION',
        'test rider count returns from 1 to 0',
        'before=' || v_before || '; after=' || v_after,
        CASE WHEN v_before = 1 AND v_after = 0 THEN 'Y' ELSE 'N' END);
END;
/

-- 2. Explicit cursor and package summary using a real rider.
BEGIN
    prc_print_rider_summary('579236');
END;
/

-- 3. Boundary tests; all test data is rolled back but results are kept.
DECLARE
    v_rider_id   riders.rider_id%TYPE;
    v_daily_id   daily_operations.daily_id%TYPE;
    v_daily_id_2 daily_operations.daily_id%TYPE;
    v_zero_profit NUMBER;
    v_null_profit NUMBER;
    v_count      NUMBER;
    v_rows       NUMBER;
    v_valid      VARCHAR2(1);
    v_duplicate_sqlcode NUMBER;
    v_riders_before_rollback NUMBER;
    v_riders_after_rollback NUMBER;
    v_days_before_rollback NUMBER;
    v_days_after_rollback NUMBER;

    PROCEDURE log_result (
        p_test_name IN mototrack_phase5_test_log.test_name%TYPE,
        p_expected  IN mototrack_phase5_test_log.expected%TYPE,
        p_actual    IN mototrack_phase5_test_log.actual%TYPE,
        p_passed    IN mototrack_phase5_test_log.passed%TYPE) IS
    BEGIN
        INSERT INTO mototrack_phase5_test_log(test_name, expected, actual, passed)
        VALUES (p_test_name, p_expected, p_actual, p_passed);
    END log_result;
BEGIN
    v_valid := fn_is_rider_code_valid('NO_SUCH_RIDER');
    log_result('EDGE_UNKNOWN_RIDER_VALIDATION', 'N', v_valid,
               CASE WHEN v_valid = 'N' THEN 'Y' ELSE 'N' END);

    SAVEPOINT phase5_edge_start;

    INSERT INTO riders (rider_code)
    VALUES ('PHASE5_EDGE_29289')
    RETURNING rider_id INTO v_rider_id;

    prc_add_daily_operation(
        'PHASE5_EDGE_29289', 'BASELINE_FUEL', DATE '2023-12-30',
        10, 30, 5, 0, 0, 0, 0, 0, NULL, NULL, v_daily_id);

    v_zero_profit := fn_calculate_daily_profit(v_daily_id);
    v_count := fn_get_complete_day_count('PHASE5_EDGE_29289');

    prc_add_daily_operation(
        'PHASE5_EDGE_29289', 'BASELINE_FUEL', DATE '2023-12-29',
        10, 30, 5, 100, 20, NULL, NULL, NULL, NULL, NULL, v_daily_id_2);
    v_null_profit := fn_calculate_daily_profit(v_daily_id_2);

    prc_build_profit_snapshot(
        'BASELINE_FUEL', DATE '1900-01-01', v_rows);

    BEGIN
        prc_add_daily_operation(
            'PHASE5_EDGE_29289', 'BASELINE_FUEL', DATE '2023-12-30',
            10, 30, 5, 0, 0, 0, 0, 0, NULL, NULL, v_daily_id_2);
        v_duplicate_sqlcode := 0;
    EXCEPTION
        WHEN OTHERS THEN
            v_duplicate_sqlcode := SQLCODE;
    END;

    SELECT COUNT(*)
    INTO v_riders_before_rollback
    FROM riders
    WHERE rider_id = v_rider_id;

    SELECT COUNT(*)
    INTO v_days_before_rollback
    FROM daily_operations
    WHERE rider_id = v_rider_id;

    ROLLBACK TO phase5_edge_start;

    SELECT COUNT(*)
    INTO v_riders_after_rollback
    FROM riders
    WHERE rider_id = v_rider_id;

    SELECT COUNT(*)
    INTO v_days_after_rollback
    FROM daily_operations
    WHERE rider_id = v_rider_id;

    log_result(
        'EDGE_ZERO_AMOUNTS_ACCEPTED',
        'zero revenue, maintenance and fuel are valid; profit=0; count=1',
        'zero_profit=' || v_zero_profit
          || '; incomplete_profit=' || NVL(TO_CHAR(v_null_profit), 'NULL')
          || '; complete_count=' || v_count,
        CASE WHEN v_zero_profit = 0
                  AND v_null_profit IS NULL
                  AND v_count = 1
             THEN 'Y' ELSE 'N' END);

    log_result(
        'EDGE_DUPLICATE_DAILY_REJECTED',
        'ORA-20016 for second rider/group/date row',
        'SQLCODE=' || v_duplicate_sqlcode,
        CASE WHEN v_duplicate_sqlcode = -20016 THEN 'Y' ELSE 'N' END);

    log_result(
        'ROLLBACK_AFTER_DUPLICATE_FAILURE',
        'caller rollback removes earlier test writes after a later step fails',
        'duplicate_sqlcode=' || v_duplicate_sqlcode
          || '; riders_before=' || v_riders_before_rollback
          || '; riders_after=' || v_riders_after_rollback
          || '; days_before=' || v_days_before_rollback
          || '; days_after=' || v_days_after_rollback,
        CASE WHEN v_duplicate_sqlcode = -20016
                  AND v_riders_before_rollback = 1
                  AND v_riders_after_rollback = 0
                  AND v_days_before_rollback = 2
                  AND v_days_after_rollback = 0
             THEN 'Y' ELSE 'N' END);

    log_result(
        'EDGE_EMPTY_SNAPSHOT',
        'snapshot date with no rows returns 0 inserted rows',
        'rows_inserted=' || v_rows,
        CASE WHEN v_rows = 0 THEN 'Y' ELSE 'N' END);
END;
/

-- 4. Invalid inputs must produce clear application errors.
DECLARE
    v_id NUMBER;

    PROCEDURE log_result (
        p_test_name IN mototrack_phase5_test_log.test_name%TYPE,
        p_expected  IN mototrack_phase5_test_log.expected%TYPE,
        p_actual    IN mototrack_phase5_test_log.actual%TYPE,
        p_passed    IN mototrack_phase5_test_log.passed%TYPE) IS
    BEGIN
        INSERT INTO mototrack_phase5_test_log(test_name, expected, actual, passed)
        VALUES (p_test_name, p_expected, p_actual, p_passed);
    END log_result;
BEGIN
    BEGIN
        prc_print_rider_summary(NULL);
        log_result('INVALID_NULL_RIDER', 'ORA-20010', 'No exception', 'N');
    EXCEPTION
        WHEN OTHERS THEN
            log_result('INVALID_NULL_RIDER', 'ORA-20010', SQLERRM,
                       CASE WHEN SQLCODE = -20010 THEN 'Y' ELSE 'N' END);
    END;

    BEGIN
        prc_add_daily_operation(
            '579236', 'BASELINE_FUEL', DATE '2023-12-31',
            1, 1, 1, -1, 0, 0, 0, 0, NULL, NULL, v_id);
        log_result('INVALID_NEGATIVE_REVENUE', 'ORA-20015', 'No exception', 'N');
    EXCEPTION
        WHEN OTHERS THEN
            log_result('INVALID_NEGATIVE_REVENUE', 'ORA-20015', SQLERRM,
                       CASE WHEN SQLCODE = -20015 THEN 'Y' ELSE 'N' END);
    END;

    BEGIN
        prc_record_maintenance(
            '579236', DATE '2023-12-31', 'TYRE',
            'Invalid test', -1, NULL, v_id);
        log_result('INVALID_NEGATIVE_MAINTENANCE', 'ORA-20020', 'No exception', 'N');
    EXCEPTION
        WHEN OTHERS THEN
            log_result('INVALID_NEGATIVE_MAINTENANCE', 'ORA-20020', SQLERRM,
                       CASE WHEN SQLCODE = -20020 THEN 'Y' ELSE 'N' END);
    END;

    BEGIN
        prc_add_daily_operation(
            '579236', 'NOT_A_SOURCE', DATE '2023-12-31',
            1, 1, 1, 100, 20, 30, 20, 1.5, NULL, NULL, v_id);
        log_result('INVALID_SOURCE_GROUP', 'ORA-20014', 'No exception', 'N');
    EXCEPTION
        WHEN OTHERS THEN
            log_result('INVALID_SOURCE_GROUP', 'ORA-20014', SQLERRM,
                       CASE WHEN SQLCODE = -20014 THEN 'Y' ELSE 'N' END);
    END;

    BEGIN
        v_id := fn_calculate_rider_profit('NO_SUCH_RIDER');
        log_result('INVALID_RIDER_FUNCTION', 'ORA-20013', 'No exception', 'N');
    EXCEPTION
        WHEN OTHERS THEN
            log_result('INVALID_RIDER_FUNCTION', 'ORA-20013', SQLERRM,
                       CASE WHEN SQLCODE = -20013 THEN 'Y' ELSE 'N' END);
    END;

    BEGIN
        v_id := fn_calculate_daily_profit(-1);
        log_result('INVALID_MISSING_DAILY_PROFIT', 'ORA-20021', 'No exception', 'N');
    EXCEPTION
        WHEN OTHERS THEN
            log_result('INVALID_MISSING_DAILY_PROFIT', 'ORA-20021', SQLERRM,
                       CASE WHEN SQLCODE = -20021 THEN 'Y' ELSE 'N' END);
    END;

    BEGIN
        prc_build_profit_snapshot(
            'NOT_A_SOURCE', DATE '2023-12-31', v_id);
        log_result('INVALID_SNAPSHOT_SOURCE', 'ORA-20014', 'No exception', 'N');
    EXCEPTION
        WHEN OTHERS THEN
            log_result('INVALID_SNAPSHOT_SOURCE', 'ORA-20014', SQLERRM,
                       CASE WHEN SQLCODE = -20014 THEN 'Y' ELSE 'N' END);
    END;

    DECLARE
        v_revenue NUMBER := 100;
        v_maintenance NUMBER := 20;
        v_energy NUMBER := 30;
        v_status VARCHAR2(20);
    BEGIN
        prc_update_daily_financials(
            -1, v_revenue, v_maintenance, v_energy, v_status);
        log_result('INVALID_MISSING_DAILY_UPDATE', 'ORA-20021', 'No exception', 'N');
    EXCEPTION
        WHEN OTHERS THEN
            log_result('INVALID_MISSING_DAILY_UPDATE', 'ORA-20021', SQLERRM,
                       CASE WHEN SQLCODE = -20021 THEN 'Y' ELSE 'N' END);
    END;
END;
/

COMMIT;

PROMPT === Phase V test results ===
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       test_name, expected, actual, passed
FROM mototrack_phase5_test_log
ORDER BY test_id;
