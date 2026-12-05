-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Simple triggers that protect RIDERS and MAINTENANCE_EVENTS.

CREATE OR REPLACE TRIGGER trg_riders_write_restriction
BEFORE INSERT OR UPDATE OR DELETE ON RIDERS
DECLARE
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
            'RIDERS', v_operation, 'DENIED',
            'Write denied by weekday or public-holiday rule');
        RAISE_APPLICATION_ERROR(
            -20261,
            'MotoTrack rule: RIDERS ' || v_operation
            || ' is denied on weekdays and public holidays.');
    ELSE
        prc_log_mototrack_security_attempt(
            'RIDERS', v_operation, 'ALLOWED',
            'Write allowed outside the weekday and holiday restriction');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_maintenance_events_write_restriction
BEFORE INSERT OR UPDATE OR DELETE ON MAINTENANCE_EVENTS
DECLARE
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
            'MAINTENANCE_EVENTS', v_operation, 'DENIED',
            'Write denied by weekday or public-holiday rule');
        RAISE_APPLICATION_ERROR(
            -20262,
            'MotoTrack rule: MAINTENANCE_EVENTS ' || v_operation
            || ' is denied on weekdays and public holidays.');
    ELSE
        prc_log_mototrack_security_attempt(
            'MAINTENANCE_EVENTS', v_operation, 'ALLOWED',
            'Write allowed outside the weekday and holiday restriction');
    END IF;
END;
/
