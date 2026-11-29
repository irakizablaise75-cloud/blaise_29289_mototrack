-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Standalone bulk snapshot procedure.

CREATE OR REPLACE PROCEDURE prc_build_profit_snapshot (
    p_source_group  IN  daily_operations.source_group%TYPE,
    p_snapshot_date IN  DATE,
    p_rows_inserted OUT NUMBER) IS
BEGIN
    pkg_mototrack_phase5.prc_build_profit_snapshot(
        p_source_group, p_snapshot_date, p_rows_inserted);
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099,
            'Unable to execute profit-snapshot procedure: ' || SQLERRM);
END prc_build_profit_snapshot;
/
