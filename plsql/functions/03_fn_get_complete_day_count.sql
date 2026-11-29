-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Standalone validation function for financially complete days.

CREATE OR REPLACE FUNCTION fn_get_complete_day_count (
    p_rider_code IN riders.rider_code%TYPE)
    RETURN NUMBER IS
BEGIN
    RETURN pkg_mototrack_phase5.fn_get_complete_day_count(p_rider_code);
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099,
            'Unable to execute complete-day function: ' || SQLERRM);
END fn_get_complete_day_count;
/
