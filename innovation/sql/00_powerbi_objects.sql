-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Power BI innovation support objects (dimension views, security view,
--          optional read-only grants to the reporting user).
-- Run as BLAISE_ADMIN connected to I_29289_BLAISE_MOTOTRACK_DB after the
-- Phase IV views and Phase VI security audit table exist.
-- Re-runnable: views are replaced, grants are repeated safely.

SET SERVEROUTPUT ON;

PROMPT Current PDB (from SYS_CONTEXT):
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

PROMPT === Creating Power BI dimension views ===

-- One row per rider, used as the rider dimension in Power BI.
CREATE OR REPLACE VIEW vw_pbi_rider_dim AS
SELECT rider_id,
       rider_code
FROM riders
WITH READ ONLY;

-- One row per study group, with a friendly label for dashboard legends.
CREATE OR REPLACE VIEW vw_pbi_group_dim AS
SELECT group_code,
       group_name,
       study_phase,
       powertrain,
       control_role,
       start_date,
       end_date,
       CASE group_code
           WHEN 'BASELINE_FUEL' THEN 'Baseline - Fuel'
           WHEN 'TRANSITION_CONTROL_FUEL' THEN 'Transition Control - Fuel'
           WHEN 'TRANSITION_TREATMENT_ELECTRIC' THEN 'Transition Treatment - Electric'
           ELSE group_code
       END AS group_label
FROM source_group
WITH READ ONLY;

PROMPT === Creating Power BI security audit view (if Phase VI exists) ===

DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
      INTO v_count
      FROM all_tables
     WHERE owner = SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA')
       AND table_name = 'MOTOTRACK_SECURITY_AUDIT';

    IF v_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('MOTOTRACK_SECURITY_AUDIT not found.');
        DBMS_OUTPUT.PUT_LINE('Run plsql/run_phase6.sql first, then re-run this script.');
    ELSE
        EXECUTE IMMEDIATE q'[
            CREATE OR REPLACE VIEW vw_pbi_security_audit AS
            SELECT audit_id,
                   attempted_user,
                   attempted_at,
                   TRUNC(attempted_at) AS attempt_date,
                   table_name,
                   operation_name,
                   result,
                   details
            FROM mototrack_security_audit
            WITH READ ONLY
        ]';
        DBMS_OUTPUT.PUT_LINE('vw_pbi_security_audit created.');
    END IF;
END;
/

PROMPT === Granting read-only access to MOTOTRACK_REPORT (if it exists) ===

DECLARE
    v_user_count NUMBER;
    v_granted     NUMBER := 0;
BEGIN
    SELECT COUNT(*)
      INTO v_user_count
      FROM all_users
     WHERE username = 'MOTOTRACK_REPORT';

    IF v_user_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('MOTOTRACK_REPORT does not exist - skipped.');
        DBMS_OUTPUT.PUT_LINE('Create it as a DBA, then re-run this script.');
    ELSE
        FOR r IN (
            SELECT owner, view_name
              FROM all_views
             WHERE owner = SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA')
               AND view_name IN (
                   'VW_DAILY_PERFORMANCE',
                   'VW_RIDER_SUMMARY',
                   'VW_DAILY_TOTALS',
                   'VW_MAINTENANCE_SUMMARY',
                   'VW_PBI_RIDER_DIM',
                   'VW_PBI_GROUP_DIM',
                   'VW_PBI_SECURITY_AUDIT'
             )
        ) LOOP
            EXECUTE IMMEDIATE
                'GRANT SELECT ON ' || r.owner || '.' || r.view_name ||
                ' TO mototrack_report';
            v_granted := v_granted + 1;
            DBMS_OUTPUT.PUT_LINE('Granted SELECT on ' || r.view_name);
        END LOOP;
        DBMS_OUTPUT.PUT_LINE('Total views granted: ' || v_granted);
        DBMS_OUTPUT.PUT_LINE('Confirm the user also has CREATE SESSION.');
    END IF;
END;
/

PROMPT === Verification: Power BI views and row counts ===

SELECT owner, view_name
FROM all_views
WHERE owner = SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA')
  AND view_name LIKE 'VW_PBI_%'
ORDER BY view_name;

SELECT 'VW_DAILY_PERFORMANCE' AS object_name,
       COUNT(*) AS row_count
FROM vw_daily_performance
UNION ALL
SELECT 'VW_PBI_RIDER_DIM', COUNT(*) FROM vw_pbi_rider_dim
UNION ALL
SELECT 'VW_PBI_GROUP_DIM', COUNT(*) FROM vw_pbi_group_dim;

SELECT group_code, group_label
FROM vw_pbi_group_dim
ORDER BY group_code;

PROMPT MotoTrack Power BI support objects created and verified.
