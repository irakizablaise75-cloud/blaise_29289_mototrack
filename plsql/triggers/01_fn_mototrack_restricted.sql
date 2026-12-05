-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Return Y when a date is a weekday or is in the holiday table,
-- and save Phase VI test results independently of test-data rollback.

CREATE OR REPLACE FUNCTION fn_mototrack_is_restricted (
    p_test_date IN DATE DEFAULT NULL
) RETURN VARCHAR2
IS
    v_test_date DATE;
    v_count     NUMBER;
BEGIN
    IF p_test_date IS NOT NULL THEN
        v_test_date := p_test_date;
    ELSE
        v_test_date := NVL(pkg_mototrack_test_clock.get_date, SYSDATE);
    END IF;

    IF v_test_date IS NULL THEN
        RETURN 'Y';
    END IF;

    IF TO_CHAR(v_test_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH')
       NOT IN ('SAT', 'SUN') THEN
        RETURN 'Y';
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM mototrack_holidays
    WHERE TRUNC(holiday_date) = TRUNC(v_test_date);

    IF v_count > 0 THEN
        RETURN 'Y';
    END IF;

    RETURN 'N';
END;
/

CREATE OR REPLACE PROCEDURE prc_log_mototrack_security_attempt (
    p_table_name     IN VARCHAR2,
    p_operation_name IN VARCHAR2,
    p_result         IN VARCHAR2,
    p_details        IN VARCHAR2 DEFAULT NULL
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO mototrack_security_audit (
        attempted_user,
        table_name,
        operation_name,
        result,
        details
    ) VALUES (
        NVL(SYS_CONTEXT('USERENV', 'SESSION_USER'), USER),
        UPPER(p_table_name),
        UPPER(p_operation_name),
        UPPER(p_result),
        p_details
    );
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE prc_log_phase6_test_result (
    p_test_name IN VARCHAR2,
    p_expected  IN VARCHAR2,
    p_actual    IN VARCHAR2,
    p_outcome   IN VARCHAR2
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    DELETE FROM mototrack_phase6_test_log
    WHERE test_name = UPPER(p_test_name);

    INSERT INTO mototrack_phase6_test_log (
        test_name,
        expected,
        actual,
        outcome,
        pdb_name
    ) VALUES (
        UPPER(p_test_name),
        p_expected,
        SUBSTR(p_actual, 1, 400),
        UPPER(p_outcome),
        SYS_CONTEXT('USERENV', 'CON_NAME')
    );
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/
