-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase IV proof that each constraint type rejects invalid data.
-- Run as BLAISE_ADMIN after 02_constraints.sql; all test changes are rolled back.

SET SERVEROUTPUT ON;
WHENEVER SQLERROR CONTINUE;

PROMPT === PDB NAME (include in screenshot) ===
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

PROMPT === Constraint rejection tests with Oracle error messages ===
DECLARE
    v_created TIMESTAMP;
BEGIN
    DBMS_OUTPUT.PUT_LINE('PDB: ' || SYS_CONTEXT('USERENV', 'CON_NAME'));
    SAVEPOINT before_pk;
    BEGIN
        INSERT INTO riders (rider_id, rider_code) VALUES (900001, 'TEST_PK');
        INSERT INTO riders (rider_id, rider_code) VALUES (900001, 'TEST_PK_DUPLICATE');
        DBMS_OUTPUT.PUT_LINE('PK: FAIL - duplicate primary key was accepted');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('PK: PASS - ' || SQLERRM);
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('PK: CHECK - ' || SQLERRM);
    END;
    ROLLBACK TO before_pk;

    SAVEPOINT before_fk;
    BEGIN
        INSERT INTO daily_operations (rider_id, source_group, operating_date)
        VALUES (999999, 'BASELINE_FUEL', DATE '2099-01-01');
        DBMS_OUTPUT.PUT_LINE('FK: FAIL - missing parent was accepted');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2291 THEN
                DBMS_OUTPUT.PUT_LINE('FK: PASS - ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('FK: CHECK - ' || SQLERRM);
            END IF;
    END;
    ROLLBACK TO before_fk;

    SAVEPOINT before_not_null;
    BEGIN
        INSERT INTO riders (rider_id, rider_code) VALUES (900002, NULL);
        DBMS_OUTPUT.PUT_LINE('NOT NULL: FAIL - NULL rider_code was accepted');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -1400 THEN
                DBMS_OUTPUT.PUT_LINE('NOT NULL: PASS - ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('NOT NULL: CHECK - ' || SQLERRM);
            END IF;
    END;
    ROLLBACK TO before_not_null;

    SAVEPOINT before_unique;
    BEGIN
        INSERT INTO riders (rider_id, rider_code) VALUES (900003, 'TEST_CONSTRAINT_UK');
        INSERT INTO riders (rider_id, rider_code) VALUES (900004, 'TEST_CONSTRAINT_UK');
        DBMS_OUTPUT.PUT_LINE('UNIQUE: FAIL - duplicate business code was accepted');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('UNIQUE: PASS - ' || SQLERRM);
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('UNIQUE: CHECK - ' || SQLERRM);
    END;
    ROLLBACK TO before_unique;

    SAVEPOINT before_check;
    BEGIN
        INSERT INTO source_group (group_code, group_name, study_phase, powertrain,
                                  control_role, start_date, end_date)
        VALUES ('TEST_CHECK_GROUP', 'Test check group', 'Unknown', 'Fuel',
                'Control', DATE '2099-01-01', DATE '2099-01-02');
        DBMS_OUTPUT.PUT_LINE('CHECK: FAIL - invalid study_phase was accepted');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -2290 THEN
                DBMS_OUTPUT.PUT_LINE('CHECK: PASS - ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('CHECK: CHECK - ' || SQLERRM);
            END IF;
    END;
    ROLLBACK TO before_check;

    SAVEPOINT before_default;
    INSERT INTO riders (rider_id, rider_code) VALUES (900005, 'TEST_DEFAULT');
    SELECT created_at INTO v_created FROM riders WHERE rider_id = 900005;
    IF v_created IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('DEFAULT: PASS - created_at defaulted to ' ||
                             TO_CHAR(v_created, 'YYYY-MM-DD HH24:MI:SS'));
    ELSE
        DBMS_OUTPUT.PUT_LINE('DEFAULT: FAIL - created_at was NULL');
    END IF;
    BEGIN
        UPDATE riders SET created_at = NULL WHERE rider_id = 900005;
        DBMS_OUTPUT.PUT_LINE('DEFAULT GUARD: FAIL - NULL created_at was accepted');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE IN (-1400, -1407) THEN
                DBMS_OUTPUT.PUT_LINE('DEFAULT GUARD: PASS - ' || SQLERRM);
            ELSE
                DBMS_OUTPUT.PUT_LINE('DEFAULT GUARD: CHECK - ' || SQLERRM);
            END IF;
    END;
    ROLLBACK TO before_default;

    COMMIT;
END;
/

PROMPT === Constraint status from the data dictionary ===
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       table_name, constraint_name, constraint_type, status, validated
FROM user_constraints
WHERE table_name IN ('RIDERS', 'SOURCE_GROUP', 'DAILY_OPERATIONS',
                     'MAINTENANCE_TYPE', 'MAINTENANCE_EVENTS', 'AUDIT_LOG')
  AND constraint_name NOT LIKE 'SYS_%'
ORDER BY table_name, constraint_name;

PROMPT MotoTrack constraint tests complete; no test data was kept.
