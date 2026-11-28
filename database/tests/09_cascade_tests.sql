-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase IV demonstration of CASCADE, SET NULL and NO ACTION rules.
-- Run as BLAISE_ADMIN after 02_constraints.sql; all test changes are rolled back.

SET SERVEROUTPUT ON;
WHENEVER SQLERROR CONTINUE;

PROMPT === PDB NAME (include in screenshot) ===
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

PROMPT === Referential action tests ===
DECLARE
    v_cascade_rider_id   NUMBER;
    v_setnull_rider_id   NUMBER;
    v_noaction_rider_id  NUMBER;
    v_event_id           NUMBER;
    v_count              NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('PDB: ' || SYS_CONTEXT('USERENV', 'CON_NAME'));
    SAVEPOINT before_referential_tests;

    INSERT INTO riders (rider_code) VALUES ('TEST_CASCADE_RIDER')
        RETURNING rider_id INTO v_cascade_rider_id;
    INSERT INTO maintenance_type (type_code, type_name)
        VALUES ('TEST_CASCADE_TYPE', 'Test cascade type');
    INSERT INTO maintenance_events (rider_id, maintenance_date, maintenance_type, amount_kes)
        VALUES (v_cascade_rider_id, DATE '2099-01-01', 'TEST_CASCADE_TYPE', 100)
        RETURNING maintenance_event_id INTO v_event_id;

    DELETE FROM riders WHERE rider_id = v_cascade_rider_id;
    SELECT COUNT(*) INTO v_count
    FROM maintenance_events WHERE maintenance_event_id = v_event_id;
    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('ON DELETE CASCADE: PASS - child event was deleted with the rider');
    ELSE
        DBMS_OUTPUT.PUT_LINE('ON DELETE CASCADE: FAIL - child event still exists');
    END IF;

    INSERT INTO riders (rider_code) VALUES ('TEST_SETNULL_RIDER')
        RETURNING rider_id INTO v_setnull_rider_id;
    INSERT INTO maintenance_type (type_code, type_name)
        VALUES ('TEST_SETNULL_TYPE', 'Test set null type');
    INSERT INTO maintenance_events (rider_id, maintenance_date, maintenance_type, amount_kes)
        VALUES (v_setnull_rider_id, DATE '2099-01-02', 'TEST_SETNULL_TYPE', 200)
        RETURNING maintenance_event_id INTO v_event_id;

    DELETE FROM maintenance_type WHERE type_code = 'TEST_SETNULL_TYPE';
    SELECT COUNT(*) INTO v_count
    FROM maintenance_events
    WHERE maintenance_event_id = v_event_id AND maintenance_type IS NULL;
    IF v_count = 1 THEN
        DBMS_OUTPUT.PUT_LINE('ON DELETE SET NULL: PASS - child event type became NULL');
    ELSE
        DBMS_OUTPUT.PUT_LINE('ON DELETE SET NULL: FAIL - child event type was not cleared');
    END IF;

    INSERT INTO riders (rider_code) VALUES ('TEST_NOACTION_RIDER')
        RETURNING rider_id INTO v_noaction_rider_id;
    INSERT INTO daily_operations (rider_id, source_group, operating_date, revenue_kes)
        VALUES (v_noaction_rider_id, 'BASELINE_FUEL', DATE '2099-01-03', 500);

    BEGIN
        DELETE FROM riders WHERE rider_id = v_noaction_rider_id;
        DBMS_OUTPUT.PUT_LINE('NO ACTION: FAIL - parent with daily rows was deleted');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2292 THEN
                SELECT COUNT(*) INTO v_count
                FROM riders WHERE rider_id = v_noaction_rider_id;
                IF v_count = 1 THEN
                    DBMS_OUTPUT.PUT_LINE('NO ACTION: PASS - ' || SQLERRM);
                ELSE
                    DBMS_OUTPUT.PUT_LINE('NO ACTION: FAIL - child removed unexpectedly');
                END IF;
            ELSE
                DBMS_OUTPUT.PUT_LINE('NO ACTION: CHECK - ' || SQLERRM);
            END IF;
    END;

    ROLLBACK TO before_referential_tests;
    COMMIT;
END;
/

PROMPT === Foreign-key rules from the data dictionary ===
SELECT c.constraint_name, c.table_name, r.table_name AS parent_table,
       CASE WHEN c.delete_rule = 'CASCADE' THEN 'ON DELETE CASCADE'
            WHEN c.delete_rule = 'SET NULL' THEN 'ON DELETE SET NULL'
            ELSE 'NO ACTION (Oracle default)' END AS delete_rule
FROM user_constraints c
JOIN user_constraints r ON r.constraint_name = c.r_constraint_name
                       AND r.owner = c.owner
WHERE c.constraint_type = 'R'
  AND c.table_name IN ('DAILY_OPERATIONS', 'MAINTENANCE_EVENTS')
ORDER BY c.table_name, c.constraint_name;

PROMPT MotoTrack referential action tests complete; no test data was kept.
