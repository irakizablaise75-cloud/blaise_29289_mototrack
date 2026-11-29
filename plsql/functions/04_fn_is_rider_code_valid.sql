-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Standalone lookup function for rider-code validation.

CREATE OR REPLACE FUNCTION fn_is_rider_code_valid (
    p_rider_code IN riders.rider_code%TYPE)
    RETURN VARCHAR2 IS
BEGIN
    RETURN pkg_mototrack_phase5.fn_is_rider_code_valid(p_rider_code);
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099,
            'Unable to execute rider validation function: ' || SQLERRM);
END fn_is_rider_code_valid;
/
