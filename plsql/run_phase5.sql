-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Run all Phase V object scripts in dependency order.

SET SERVEROUTPUT ON;
SET DEFINE OFF;
SET ECHO ON;
WHENEVER SQLERROR EXIT FAILURE;

@@packages/00_create_phase5_support.sql
@@packages/01_pkg_mototrack_phase5_spec.sql
@@packages/02_pkg_mototrack_phase5_body.sql

PROMPT === Phase V standalone functions ===
@@functions/01_fn_calculate_daily_profit.sql
@@functions/02_fn_calculate_rider_profit.sql
@@functions/03_fn_get_complete_day_count.sql
@@functions/04_fn_is_rider_code_valid.sql
@@functions/05_fn_get_snapshot_total.sql

PROMPT === Phase V standalone procedures ===
@@procedures/01_prc_add_daily_operation.sql
@@procedures/02_prc_record_maintenance.sql
@@procedures/03_prc_update_daily_financials.sql
@@procedures/04_prc_build_profit_snapshot.sql
@@procedures/05_prc_print_rider_summary.sql

PROMPT === Phase V compiled objects ===
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       object_name, object_type, status
FROM user_objects
WHERE object_name LIKE 'PKG_MOTOTRACK_PHASE5%'
   OR object_name LIKE 'PRC_%'
   OR object_name LIKE 'FN_%'
   OR object_name LIKE 'MOTOTRACK_PHASE5%'
ORDER BY object_type, object_name;

PROMPT === Phase V compilation errors (no rows means all objects compiled) ===
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       name, type, line, position, text
FROM user_errors
WHERE name LIKE 'PKG_MOTOTRACK_PHASE5%'
   OR name LIKE 'PRC_%'
   OR name LIKE 'FN_%'
ORDER BY name, type, line, position;

PROMPT Phase V object compilation complete.
