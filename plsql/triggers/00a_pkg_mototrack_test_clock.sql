-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Session-scoped test clock for deterministic Phase VI date tests.

CREATE OR REPLACE PACKAGE pkg_mototrack_test_clock AS
    PROCEDURE set_date(p_test_date IN DATE);
    PROCEDURE clear_date;
    FUNCTION get_date RETURN DATE;
END pkg_mototrack_test_clock;
/

CREATE OR REPLACE PACKAGE BODY pkg_mototrack_test_clock AS
    g_test_date DATE;

    PROCEDURE set_date(p_test_date IN DATE) IS
    BEGIN
        g_test_date := TRUNC(p_test_date);
    END set_date;

    PROCEDURE clear_date IS
    BEGIN
        g_test_date := NULL;
    END clear_date;

    FUNCTION get_date RETURN DATE IS
    BEGIN
        RETURN g_test_date;
    END get_date;
END pkg_mototrack_test_clock;
/
