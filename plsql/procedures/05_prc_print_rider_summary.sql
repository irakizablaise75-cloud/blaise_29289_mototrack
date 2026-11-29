-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Explicit-cursor procedure for a rider's day-level summary.

CREATE OR REPLACE PROCEDURE prc_print_rider_summary (
    p_rider_code IN riders.rider_code%TYPE) IS
    v_rider_id riders.rider_id%TYPE;

    CURSOR c_rider_days IS
        SELECT d.operating_date,
               d.source_group,
               d.revenue_kes,
               d.maintenance_kes,
               pkg_mototrack_phase5.fn_calculate_daily_profit(d.daily_id)
                   AS profit_kes
        FROM daily_operations d
        WHERE d.rider_id = v_rider_id
        ORDER BY d.operating_date, d.source_group;

    TYPE t_rider_day IS RECORD (
        operating_date daily_operations.operating_date%TYPE,
        source_group   daily_operations.source_group%TYPE,
        revenue_kes    daily_operations.revenue_kes%TYPE,
        maintenance_kes daily_operations.maintenance_kes%TYPE,
        profit_kes     NUMBER);
    v_day t_rider_day;
BEGIN
    IF p_rider_code IS NULL THEN
        RAISE_APPLICATION_ERROR(-20010, 'Rider code is required.');
    END IF;

    SELECT rider_id
    INTO v_rider_id
    FROM riders
    WHERE rider_code = UPPER(TRIM(p_rider_code));

    DBMS_OUTPUT.PUT_LINE(
        'PDB=' || SYS_CONTEXT('USERENV', 'CON_NAME')
        || ' | Rider ' || p_rider_code
        || ' | complete-day profit='
        || pkg_mototrack_phase5.fn_calculate_rider_profit(p_rider_code));

    OPEN c_rider_days;
    LOOP
        FETCH c_rider_days INTO v_day;
        EXIT WHEN c_rider_days%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(
            'PDB=' || SYS_CONTEXT('USERENV', 'CON_NAME')
            || ' | ' || TO_CHAR(v_day.operating_date, 'YYYY-MM-DD')
            || ' | ' || v_day.source_group
            || ' | revenue=' || NVL(TO_CHAR(v_day.revenue_kes), 'NULL')
            || ' | maintenance='
            || NVL(TO_CHAR(v_day.maintenance_kes), 'NULL')
            || ' | profit=' || NVL(TO_CHAR(v_day.profit_kes), 'NULL'));
    END LOOP;
    CLOSE c_rider_days;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20013, 'Rider code was not found.');
    WHEN OTHERS THEN
        IF c_rider_days%ISOPEN THEN
            CLOSE c_rider_days;
        END IF;
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099,
            'Unable to print rider summary: ' || SQLERRM);
END prc_print_rider_summary;
/
