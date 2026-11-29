-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Standalone maintenance procedure delegating to the Phase V package.

CREATE OR REPLACE PROCEDURE prc_record_maintenance (
    p_rider_code       IN  riders.rider_code%TYPE,
    p_maintenance_date IN  maintenance_events.maintenance_date%TYPE,
    p_maintenance_type IN  maintenance_events.maintenance_type%TYPE,
    p_description      IN  maintenance_events.description%TYPE,
    p_amount_kes       IN  maintenance_events.amount_kes%TYPE,
    p_odometer_km      IN  maintenance_events.odometer_km%TYPE,
    p_event_id         OUT maintenance_events.maintenance_event_id%TYPE) IS
BEGIN
    pkg_mototrack_phase5.prc_record_maintenance(
        p_rider_code, p_maintenance_date, p_maintenance_type,
        p_description, p_amount_kes, p_odometer_km, p_event_id);
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099,
            'Unable to execute maintenance procedure: ' || SQLERRM);
END prc_record_maintenance;
/
