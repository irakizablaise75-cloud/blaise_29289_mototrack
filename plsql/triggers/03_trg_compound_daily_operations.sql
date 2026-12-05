-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Compound trigger that protects DAILY_OPERATIONS and demonstrates
-- per-row restriction handling for multi-row statements.

CREATE OR REPLACE TRIGGER trg_daily_operations_write_restriction
FOR INSERT OR UPDATE OR DELETE ON DAILY_OPERATIONS
COMPOUND TRIGGER

    BEFORE EACH ROW IS
        v_operation VARCHAR2(10);
    BEGIN
        IF INSERTING THEN
            v_operation := 'INSERT';
        ELSIF UPDATING THEN
            v_operation := 'UPDATE';
        ELSE
            v_operation := 'DELETE';
        END IF;

        IF fn_mototrack_is_restricted() = 'Y' THEN
            prc_log_mototrack_security_attempt(
                'DAILY_OPERATIONS', v_operation, 'DENIED',
                'Compound trigger rejected row');
            RAISE_APPLICATION_ERROR(
                -20263,
                'MotoTrack rule: DAILY_OPERATIONS ' || v_operation
                || ' is denied on weekdays and public holidays.');
        ELSE
            prc_log_mototrack_security_attempt(
                'DAILY_OPERATIONS', v_operation, 'ALLOWED',
                'Compound trigger allowed row');
        END IF;
    END BEFORE EACH ROW;

END trg_daily_operations_write_restriction;
/
