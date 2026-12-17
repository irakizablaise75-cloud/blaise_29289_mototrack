-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Demonstrate rejected primary-key, foreign-key, unique, not-null
--          and check-constraint violations, plus the created-at default.
-- Run as BLAISE_ADMIN after 02_constraints.sql and before Phase VI triggers.

SET SERVEROUTPUT ON;
SET DEFINE OFF;
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

DECLARE
    l_rider_id riders.rider_id%TYPE;
    l_rider_code riders.rider_code%TYPE;
    l_created_at riders.created_at%TYPE;
    l_failures PLS_INTEGER := 0;

    PROCEDURE expect_constraint_error (
        p_test_name          IN VARCHAR2,
        p_sql                IN VARCHAR2,
        p_expected_sqlcode   IN NUMBER,
        p_constraint_name    IN VARCHAR2 DEFAULT NULL
    ) IS
        l_actual_sqlcode NUMBER;
        l_actual_message VARCHAR2(1000);
    BEGIN
        SAVEPOINT phase4_constraint_case;
        BEGIN
            EXECUTE IMMEDIATE p_sql;
            DBMS_OUTPUT.PUT_LINE(
                'FAIL ' || p_test_name || ': statement was not rejected.');
            l_failures := l_failures + 1;
            ROLLBACK TO phase4_constraint_case;
        EXCEPTION
            WHEN OTHERS THEN
                l_actual_sqlcode := SQLCODE;
                l_actual_message := SQLERRM;
                ROLLBACK TO phase4_constraint_case;
                IF l_actual_sqlcode = p_expected_sqlcode
                   AND (p_constraint_name IS NULL
                        OR INSTR(UPPER(l_actual_message),
                                 UPPER(p_constraint_name)) > 0) THEN
                    DBMS_OUTPUT.PUT_LINE(
                        'PASS ' || p_test_name || ' rejected as expected: '
                        || l_actual_message);
                ELSE
                    DBMS_OUTPUT.PUT_LINE(
                        'FAIL ' || p_test_name || ': unexpected error '
                        || l_actual_message);
                    l_failures := l_failures + 1;
                END IF;
        END;
    END expect_constraint_error;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'I_29289_BLAISE_MOTOTRACK_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20044,
            'Run the constraint tests in I_29289_BLAISE_MOTOTRACK_DB.');
    END IF;

    SELECT MIN(rider_id), MIN(rider_code)
    INTO l_rider_id, l_rider_code
    FROM riders;

    IF l_rider_id IS NULL OR l_rider_code IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20045,
            'Load at least one rider before running constraint tests.');
    END IF;

    expect_constraint_error(
        'PRIMARY KEY pk_riders',
        'INSERT INTO riders (rider_id, rider_code) VALUES ('
            || TO_CHAR(l_rider_id)
            || ', ''CONSTRAINT_PK_TEST_29289'')',
        -1,
        'PK_RIDERS');

    expect_constraint_error(
        'UNIQUE uq_riders_code',
        'INSERT INTO riders (rider_code) VALUES ('''
            || REPLACE(l_rider_code, '''', '''''') || ''')',
        -1,
        'UQ_RIDERS_CODE');

    expect_constraint_error(
        'NOT NULL nn_riders_code',
        'INSERT INTO riders (rider_code) VALUES (NULL)',
        -1400);

    expect_constraint_error(
        'FOREIGN KEY fk_daily_riders',
        'INSERT INTO daily_operations '
            || '(rider_id, source_group, operating_date) '
            || 'VALUES (-999999999, ''BASELINE_FUEL'', DATE ''1900-01-02'')',
        -2291,
        'FK_DAILY_RIDERS');

    expect_constraint_error(
        'CHECK ck_source_group_phase',
        'UPDATE source_group SET study_phase = ''Invalid'' '
            || 'WHERE group_code = ''BASELINE_FUEL''',
        -2290,
        'CK_SOURCE_GROUP_PHASE');

    SAVEPOINT phase4_default_case;
    INSERT INTO riders (rider_code)
    VALUES ('PHASE4_DEFAULT_TEST_29289');
    SELECT created_at
    INTO l_created_at
    FROM riders
    WHERE rider_code = 'PHASE4_DEFAULT_TEST_29289';
    IF l_created_at IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS DEFAULT SYSTIMESTAMP supplied CREATED_AT.');
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL DEFAULT SYSTIMESTAMP did not supply CREATED_AT.');
        l_failures := l_failures + 1;
    END IF;
    ROLLBACK TO phase4_default_case;

    IF l_failures > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20049,
            'One or more Phase IV constraint tests failed.');
    END IF;
END;
/

ROLLBACK;
