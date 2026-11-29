-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Standalone calculation function for one daily operation.

CREATE OR REPLACE FUNCTION fn_calculate_daily_profit (
    p_daily_id IN daily_operations.daily_id%TYPE)
    RETURN NUMBER IS
BEGIN
    RETURN pkg_mototrack_phase5.fn_calculate_daily_profit(p_daily_id);
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099,
            'Unable to execute daily profit function: ' || SQLERRM);
END fn_calculate_daily_profit;
/
