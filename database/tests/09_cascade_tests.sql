-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Demonstrate ON DELETE CASCADE, ON DELETE SET NULL and NO ACTION.
-- Run as BLAISE_ADMIN after 02_constraints.sql and run_phase6.sql.

SET SERVEROUTPUT ON;
SET DEFINE OFF;
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

DECLARE
    l_cascade_rider_id riders.rider_id%TYPE;
    l_set_null_rider_id riders.rider_id%TYPE;
    l_no_action_rider_id riders.rider_id%TYPE;
    l_event_count NUMBER;
    l_null_type_count NUMBER;
    l_sqlcode NUMBER;
    l_message VARCHAR2(1000);
    l_test_date DATE;
    l_failures PLS_INTEGER := 0;
    l_test_type_code maintenance_type.type_code%TYPE :=
        'P4TYPE' || SUBSTR(RAWTOHEX(SYS_GUID()), 1, 8);
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'I_29289_BLAISE_MOTOTRACK_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20046,
            'Run delete-rule tests in I_29289_BLAISE_MOTOTRACK_DB.');
    END IF;

    SELECT MIN(candidate_date)
    INTO l_test_date
    FROM (
        SELECT TRUNC(SYSDATE) + LEVEL AS candidate_date
        FROM dual
        CONNECT BY LEVEL <= 30
    )
    WHERE TO_CHAR(candidate_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH')
              IN ('SAT', 'SUN')
      AND NOT EXISTS (
          SELECT 1
          FROM mototrack_holidays h
          WHERE TRUNC(h.holiday_date) = candidate_date
      );

    IF l_test_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20048,
            'Could not find a non-holiday weekend date for the test clock.');
    END IF;

    pkg_mototrack_test_clock.set_date(l_test_date);
    DBMS_OUTPUT.PUT_LINE(
        'Phase IV test clock set to '
        || TO_CHAR(l_test_date, 'YYYY-MM-DD') || '.');

    SAVEPOINT phase4_delete_rules_start;

    INSERT INTO riders (rider_code)
    VALUES ('PH4_CASCADE_' || SUBSTR(RAWTOHEX(SYS_GUID()), 1, 8))
    RETURNING rider_id INTO l_cascade_rider_id;

    INSERT INTO maintenance_events (
        rider_id, maintenance_date, maintenance_type, amount_kes
    ) VALUES (
        l_cascade_rider_id, DATE '2023-12-30', 'OIL', 100
    );

    DELETE FROM riders WHERE rider_id = l_cascade_rider_id;
    SELECT COUNT(*) INTO l_event_count
    FROM maintenance_events
    WHERE rider_id = l_cascade_rider_id;

    IF l_event_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS ON DELETE CASCADE removed the rider maintenance event.');
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL ON DELETE CASCADE left ' || l_event_count || ' event(s).');
        l_failures := l_failures + 1;
    END IF;

    INSERT INTO maintenance_type (type_code, type_name, description)
    VALUES (l_test_type_code, 'Phase IV temporary type', 'Delete-rule test');

    INSERT INTO riders (rider_code)
    VALUES ('PH4_SET_NULL_' || SUBSTR(RAWTOHEX(SYS_GUID()), 1, 8))
    RETURNING rider_id INTO l_set_null_rider_id;

    INSERT INTO maintenance_events (
        rider_id, maintenance_date, maintenance_type, amount_kes
    ) VALUES (
        l_set_null_rider_id, DATE '2023-12-30', l_test_type_code, 200
    );

    DELETE FROM maintenance_type WHERE type_code = l_test_type_code;
    SELECT COUNT(*) INTO l_null_type_count
    FROM maintenance_events
    WHERE rider_id = l_set_null_rider_id
      AND maintenance_type IS NULL;

    IF l_null_type_count = 1 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS ON DELETE SET NULL preserved the event and cleared its type.');
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL ON DELETE SET NULL did not preserve the expected event.');
        l_failures := l_failures + 1;
    END IF;

    INSERT INTO riders (rider_code)
    VALUES ('PH4_NO_ACTION_' || SUBSTR(RAWTOHEX(SYS_GUID()), 1, 8))
    RETURNING rider_id INTO l_no_action_rider_id;

    INSERT INTO daily_operations (
        rider_id, source_group, operating_date, distance_km
    ) VALUES (
        l_no_action_rider_id, 'BASELINE_FUEL', DATE '1900-01-03', 1
    );

    BEGIN
        DELETE FROM riders WHERE rider_id = l_no_action_rider_id;
        DBMS_OUTPUT.PUT_LINE(
            'FAIL NO ACTION: parent delete was not rejected.');
        l_failures := l_failures + 1;
    EXCEPTION
        WHEN OTHERS THEN
            l_sqlcode := SQLCODE;
            l_message := SQLERRM;
            IF l_sqlcode = -2292 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'PASS NO ACTION rejected the parent delete: ' || l_message);
            ELSE
                DBMS_OUTPUT.PUT_LINE(
                    'FAIL NO ACTION returned an unexpected error: ' || l_message);
                l_failures := l_failures + 1;
            END IF;
    END;

    SELECT COUNT(*) INTO l_event_count
    FROM riders
    WHERE rider_id = l_no_action_rider_id;

    IF l_event_count = 1 THEN
        DBMS_OUTPUT.PUT_LINE(
            'PASS NO ACTION retained the parent with dependent daily history.');
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'FAIL NO ACTION did not retain the parent row.');
        l_failures := l_failures + 1;
    END IF;

    IF l_failures > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20050,
            'One or more Phase IV delete-rule tests failed.');
    END IF;

    ROLLBACK TO phase4_delete_rules_start;
    DBMS_OUTPUT.PUT_LINE(
        'All delete-rule test rows rolled back; original project data unchanged.');
    pkg_mototrack_test_clock.clear_date;
EXCEPTION
    WHEN OTHERS THEN
        pkg_mototrack_test_clock.clear_date;
        RAISE;
END;
/

ROLLBACK;
