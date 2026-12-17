-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Create Phase IV foreign-key, composite and function-based indexes.
-- Run as BLAISE_ADMIN after 07_load_tables.sql so the execution-plan comparison
-- uses representative data. All indexes are stored in MOTOTRACK_IDX.

SET SERVEROUTPUT ON;
SET VERIFY OFF;
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

DECLARE
    l_daily_rows NUMBER;
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'I_29289_BLAISE_MOTOTRACK_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20033,
            'Connect to I_29289_BLAISE_MOTOTRACK_DB before creating indexes.');
    END IF;

    SELECT COUNT(*) INTO l_daily_rows FROM daily_operations;
    IF l_daily_rows = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20031,
            'Load DAILY_OPERATIONS before running 03_indexes.sql.');
    END IF;
END;
/

BEGIN
    FOR r IN (
        SELECT index_name
        FROM user_indexes
        WHERE index_name IN (
            'IDX_DAILY_SOURCE_GROUP',
            'IDX_DAILY_OPERATIONS_RIDER_ID',
            'IDX_MAINT_EVENTS_RIDER_ID',
            'IDX_MAINT_EVENTS_TYPE',
            'IDX_DAILY_GROUP_DATE_ACTIVITY',
            'IDX_RIDERS_CODE_UPPER'
        )
    ) LOOP
        EXECUTE IMMEDIATE 'DROP INDEX ' || r.index_name;
    END LOOP;
END;
/

BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(
        ownname => USER,
        tabname => 'DAILY_OPERATIONS',
        cascade => FALSE);
END;
/

COLUMN plan_suffix NEW_VALUE plan_suffix NOPRINT
SELECT SUBSTR(RAWTOHEX(SYS_GUID()), 1, 8) AS plan_suffix FROM dual;

PROMPT === Execution plan before IDX_DAILY_SOURCE_GROUP ===
EXPLAIN PLAN SET STATEMENT_ID = 'MTB_&plan_suffix' FOR
SELECT COUNT(*)
FROM daily_operations d
WHERE d.source_group = 'TRANSITION_TREATMENT_ELECTRIC';

SELECT plan_table_output
FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'MTB_&plan_suffix', 'BASIC +PREDICATE'));

CREATE INDEX idx_daily_source_group
    ON daily_operations (source_group)
    TABLESPACE mototrack_idx;

BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(
        ownname => USER,
        tabname => 'DAILY_OPERATIONS',
        cascade => FALSE);
END;
/

PROMPT === Execution plan after IDX_DAILY_SOURCE_GROUP ===
EXPLAIN PLAN SET STATEMENT_ID = 'MTA_&plan_suffix' FOR
SELECT COUNT(*)
FROM daily_operations d
WHERE d.source_group = 'TRANSITION_TREATMENT_ELECTRIC';

SELECT plan_table_output
FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'MTA_&plan_suffix', 'BASIC +PREDICATE'));

CREATE INDEX idx_daily_operations_rider_id
    ON daily_operations (rider_id)
    TABLESPACE mototrack_idx;

CREATE INDEX idx_maint_events_rider_id
    ON maintenance_events (rider_id)
    TABLESPACE mototrack_idx;

CREATE INDEX idx_maint_events_type
    ON maintenance_events (maintenance_type)
    TABLESPACE mototrack_idx;

CREATE INDEX idx_daily_group_date_activity
    ON daily_operations (source_group, operating_date, rider_id)
    TABLESPACE mototrack_idx;

CREATE INDEX idx_riders_code_upper
    ON riders (UPPER(rider_code))
    TABLESPACE mototrack_idx;

PROMPT Phase IV indexes created in MOTOTRACK_IDX.
