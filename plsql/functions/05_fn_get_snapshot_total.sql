-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Standalone lookup function for snapshot totals.

CREATE OR REPLACE FUNCTION fn_get_snapshot_total (
    p_rider_id     IN riders.rider_id%TYPE,
    p_source_group IN daily_operations.source_group%TYPE)
    RETURN NUMBER IS
BEGIN
    RETURN pkg_mototrack_phase5.fn_get_snapshot_total(
        p_rider_id, p_source_group);
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099,
            'Unable to execute snapshot-total function: ' || SQLERRM);
END fn_get_snapshot_total;
/
