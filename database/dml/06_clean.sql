-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Trim and validate staging text, report cleaning counts and remove
--          invalid-key, invalid-value and exact duplicate records.
-- Run as BLAISE_ADMIN after 05_staging_load.sql.

SET SERVEROUTPUT ON;
SET DEFINE OFF;
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

DECLARE
    PROCEDURE clean_stage (
        p_table_name    IN VARCHAR2,
        p_column_list   IN VARCHAR2,
        p_numeric_list  IN VARCHAR2
    ) IS
        l_column        VARCHAR2(128);
        l_set_list      VARCHAR2(32767);
        l_trim_filter   VARCHAR2(32767);
        l_invalid_filter VARCHAR2(32767);
        l_sql           VARCHAR2(32767);
        l_count         NUMBER;
        l_rows          NUMBER;
        l_position      PLS_INTEGER := 1;
        l_blank_position PLS_INTEGER := 1;
    BEGIN
        l_column := REGEXP_SUBSTR(p_column_list, '[^,]+', 1, l_position);
        WHILE l_column IS NOT NULL LOOP
            l_column := TRIM(l_column);
            IF l_position > 1 THEN
                l_set_list := l_set_list || ', ';
                l_trim_filter := l_trim_filter || ' OR ';
            END IF;
            l_set_list := l_set_list
                || l_column || ' = TRIM(' || l_column || ')';
            l_trim_filter := l_trim_filter
                || l_column || ' <> TRIM(' || l_column || ')';
            l_position := l_position + 1;
            l_column := REGEXP_SUBSTR(
                p_column_list, '[^,]+', 1, l_position);
        END LOOP;

        l_sql := 'UPDATE ' || p_table_name || ' SET ' || l_set_list
            || ' WHERE ' || l_trim_filter;
        EXECUTE IMMEDIATE l_sql;
        l_rows := SQL%ROWCOUNT;
        DBMS_OUTPUT.PUT_LINE(
            p_table_name || ' trim rows changed=' || l_rows);

        l_column := REGEXP_SUBSTR(p_column_list, '[^,]+', 1, 1);
        l_invalid_filter := '';
        WHILE l_column IS NOT NULL LOOP
            l_column := TRIM(l_column);
            IF l_blank_position > 1 THEN
                l_invalid_filter := l_invalid_filter || ' OR ';
            END IF;
            l_invalid_filter := l_invalid_filter
                || '(' || l_column || ' IS NOT NULL AND TRIM('
                || l_column || ') IS NULL)';
            l_blank_position := l_blank_position + 1;
            l_column := REGEXP_SUBSTR(
                p_column_list, '[^,]+', 1, l_blank_position);
        END LOOP;

        l_sql := 'SELECT COUNT(*) FROM ' || p_table_name
            || ' WHERE ' || l_invalid_filter;
        EXECUTE IMMEDIATE l_sql INTO l_count;
        l_sql := 'UPDATE ' || p_table_name || ' SET ' || l_set_list
            || ' WHERE ' || l_invalid_filter;
        EXECUTE IMMEDIATE l_sql;
        DBMS_OUTPUT.PUT_LINE(
            p_table_name || ' whitespace-only rows normalized=' || l_count);

        EXECUTE IMMEDIATE
            'UPDATE ' || p_table_name
            || ' SET rider_code = UPPER(rider_code)'
            || ' WHERE rider_code <> UPPER(rider_code)';
        DBMS_OUTPUT.PUT_LINE(
            p_table_name || ' rider-code case variants changed='
            || SQL%ROWCOUNT);

        l_invalid_filter :=
            '(operating_date IS NOT NULL AND '
            || 'VALIDATE_CONVERSION(operating_date AS DATE, '
            || '''FXYYYY-MM-DD'') = 0)';

        l_column := REGEXP_SUBSTR(p_numeric_list, '[^,]+', 1, 1);
        l_position := 1;
        WHILE l_column IS NOT NULL LOOP
            l_column := TRIM(l_column);
            l_invalid_filter := l_invalid_filter
                || ' OR (' || l_column || ' IS NOT NULL AND '
                || 'VALIDATE_CONVERSION(' || l_column || ' AS NUMBER) = 0)';
            l_position := l_position + 1;
            l_column := REGEXP_SUBSTR(
                p_numeric_list, '[^,]+', 1, l_position);
        END LOOP;

        l_sql := 'SELECT COUNT(*) FROM ' || p_table_name
            || ' WHERE ' || l_invalid_filter;
        EXECUTE IMMEDIATE l_sql INTO l_count;
        DBMS_OUTPUT.PUT_LINE(
            p_table_name || ' invalid date/numeric candidates=' || l_count);
        l_sql := 'DELETE FROM ' || p_table_name
            || ' WHERE ' || l_invalid_filter;
        EXECUTE IMMEDIATE l_sql;
        l_rows := SQL%ROWCOUNT;
        DBMS_OUTPUT.PUT_LINE(
            p_table_name || ' invalid date/numeric rows removed=' || l_rows);

        l_sql := 'DELETE FROM ' || p_table_name
            || ' WHERE rider_code IS NULL OR operating_date IS NULL';
        EXECUTE IMMEDIATE l_sql;
        l_rows := SQL%ROWCOUNT;
        DBMS_OUTPUT.PUT_LINE(
            p_table_name || ' missing rider/date rows removed=' || l_rows);

        l_sql := 'DELETE FROM ' || p_table_name
            || ' WHERE ROWID IN ('
            || 'SELECT duplicate_rowid FROM ('
            || 'SELECT ROWID AS duplicate_rowid, '
            || 'ROW_NUMBER() OVER (PARTITION BY ' || p_column_list
            || ' ORDER BY ROWID) AS rn '
            || 'FROM ' || p_table_name
            || ') WHERE rn > 1)';
        EXECUTE IMMEDIATE l_sql;
        l_rows := SQL%ROWCOUNT;
        DBMS_OUTPUT.PUT_LINE(
            p_table_name || ' exact duplicate rows removed=' || l_rows);
    END clean_stage;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'I_29289_BLAISE_MOTOTRACK_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20042,
            'Connect to I_29289_BLAISE_MOTOTRACK_DB before cleaning data.');
    END IF;

    clean_stage(
        'STG_DAILY_BASELINE_FUEL',
        'RIDER_CODE,OPERATING_DATE,DISTANCE_KM,DURATION_MIN,IDLE_TIME_MIN,'
        || 'REVENUE_KES,MAINTENANCE_KES,FUEL_COST_KES,'
        || 'FUEL_UNIT_COST_KES_PER_L,FUEL_AMOUNT_L',
        'DISTANCE_KM,DURATION_MIN,IDLE_TIME_MIN,REVENUE_KES,'
        || 'MAINTENANCE_KES,FUEL_COST_KES,FUEL_UNIT_COST_KES_PER_L,'
        || 'FUEL_AMOUNT_L');

    clean_stage(
        'STG_DAILY_TRANSITION_FUEL',
        'RIDER_CODE,OPERATING_DATE,DISTANCE_KM,DURATION_MIN,IDLE_TIME_MIN,'
        || 'REVENUE_KES,MAINTENANCE_KES,FUEL_COST_KES,'
        || 'FUEL_UNIT_COST_KES_PER_L,FUEL_AMOUNT_L',
        'DISTANCE_KM,DURATION_MIN,IDLE_TIME_MIN,REVENUE_KES,'
        || 'MAINTENANCE_KES,FUEL_COST_KES,FUEL_UNIT_COST_KES_PER_L,'
        || 'FUEL_AMOUNT_L');

    clean_stage(
        'STG_DAILY_TRANSITION_ELECTRIC',
        'RIDER_CODE,OPERATING_DATE,DISTANCE_KM,DURATION_MIN,IDLE_TIME_MIN,'
        || 'REVENUE_KES,MAINTENANCE_KES,BATTERY_SWAP_COST_KES,KWH_CHARGING',
        'DISTANCE_KM,DURATION_MIN,IDLE_TIME_MIN,REVENUE_KES,'
        || 'MAINTENANCE_KES,BATTERY_SWAP_COST_KES,KWH_CHARGING');
END;
/

COMMIT;
PROMPT Staging cleanup complete; review every reported row count above.
