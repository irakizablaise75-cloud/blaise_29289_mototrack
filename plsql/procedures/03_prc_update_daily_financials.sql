-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Standalone IN OUT financial-update procedure.

CREATE OR REPLACE PROCEDURE prc_update_daily_financials (
    p_daily_id        IN     daily_operations.daily_id%TYPE,
    p_revenue_kes     IN OUT daily_operations.revenue_kes%TYPE,
    p_maintenance_kes IN OUT daily_operations.maintenance_kes%TYPE,
    p_energy_cost     IN OUT NUMBER,
    p_status          OUT    VARCHAR2) IS
BEGIN
    pkg_mototrack_phase5.prc_update_daily_financials(
        p_daily_id, p_revenue_kes, p_maintenance_kes,
        p_energy_cost, p_status);
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099,
            'Unable to execute financial-update procedure: ' || SQLERRM);
END prc_update_daily_financials;
/
