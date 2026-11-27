-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase IV indexes stored in MOTOTRACK_IDX, with before/after execution plans.
-- Run as BLAISE_ADMIN after 02_constraints.sql and after the data load for realistic plans.

SET SERVEROUTPUT ON;

PROMPT Current PDB (from SYS_CONTEXT):
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'DAILY_OPERATIONS');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'RIDERS');
END;
/

PROMPT === Execution plan BEFORE the group/date index ===
DELETE FROM plan_table;
EXPLAIN PLAN FOR
SELECT rider_id, operating_date, revenue_kes
FROM daily_operations
WHERE source_group = 'BASELINE_FUEL'
  AND operating_date BETWEEN DATE '2023-11-13' AND DATE '2023-11-26';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', NULL, 'BASIC'));

BEGIN
    FOR i IN (
        SELECT index_name FROM user_indexes
        WHERE index_name IN ('IDX_DAILY_OPERATIONS_RIDER_ID', 'IDX_DAILY_SOURCE_GROUP',
                            'IDX_MAINT_EVENTS_RIDER_ID', 'IDX_MAINT_EVENTS_TYPE',
                            'IDX_DAILY_GROUP_DATE_ACTIVITY', 'IDX_RIDERS_CODE_UPPER')
    ) LOOP
        EXECUTE IMMEDIATE 'DROP INDEX "' || i.index_name || '"';
    END LOOP;
END;
/

PROMPT === Creating indexes ===

-- idx_daily_operations_rider_id: indexes the FK used to join daily facts to riders.
CREATE INDEX idx_daily_operations_rider_id
    ON daily_operations(rider_id) TABLESPACE MOTOTRACK_IDX;

-- idx_daily_source_group: indexes the group FK used in every group comparison report.
CREATE INDEX idx_daily_source_group
    ON daily_operations(source_group) TABLESPACE MOTOTRACK_IDX;

-- idx_maint_events_rider_id: indexes the FK used when listing events for one rider.
CREATE INDEX idx_maint_events_rider_id
    ON maintenance_events(rider_id) TABLESPACE MOTOTRACK_IDX;

-- idx_maint_events_type: indexes the FK used by the ON DELETE SET NULL lookup.
CREATE INDEX idx_maint_events_type
    ON maintenance_events(maintenance_type) TABLESPACE MOTOTRACK_IDX;

-- idx_daily_group_date_activity: composite index for group-and-date range reports.
CREATE INDEX idx_daily_group_date_activity
    ON daily_operations(source_group, operating_date, rider_id) TABLESPACE MOTOTRACK_IDX;

-- idx_riders_code_upper: function-based index for case-insensitive rider-code lookup.
CREATE INDEX idx_riders_code_upper
    ON riders(UPPER(rider_code)) TABLESPACE MOTOTRACK_IDX;

BEGIN
    DBMS_STATS.GATHER_INDEX_STATS(USER, 'IDX_DAILY_GROUP_DATE_ACTIVITY');
END;
/

PROMPT === Execution plan AFTER the group/date index ===
DELETE FROM plan_table;
EXPLAIN PLAN FOR
SELECT rider_id, operating_date, revenue_kes
FROM daily_operations
WHERE source_group = 'BASELINE_FUEL'
  AND operating_date BETWEEN DATE '2023-11-13' AND DATE '2023-11-26';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY('PLAN_TABLE', NULL, 'BASIC'));

SELECT index_name, index_type, uniqueness, tablespace_name
FROM user_indexes
WHERE table_name IN ('RIDERS', 'SOURCE_GROUP', 'DAILY_OPERATIONS',
                     'MAINTENANCE_TYPE', 'MAINTENANCE_EVENTS', 'AUDIT_LOG')
ORDER BY table_name, index_name;

PROMPT MotoTrack indexes created in MOTOTRACK_IDX.
