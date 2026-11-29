-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Standalone calculation function for a rider.

CREATE OR REPLACE FUNCTION fn_calculate_rider_profit (
    p_rider_code IN riders.rider_code%TYPE)
    RETURN NUMBER IS
BEGIN
    RETURN pkg_mototrack_phase5.fn_calculate_rider_profit(p_rider_code);
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099,
            'Unable to execute rider profit function: ' || SQLERRM);
END fn_calculate_rider_profit;
/
