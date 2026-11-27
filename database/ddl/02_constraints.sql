-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Phase IV named constraints and referential actions.
-- Run as BLAISE_ADMIN after 01_create_tables.sql.

SET SERVEROUTPUT ON;

PROMPT Current PDB (from SYS_CONTEXT):
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

PROMPT === Adding foreign keys with explicit referential actions ===

ALTER TABLE daily_operations ADD CONSTRAINT fk_daily_riders
    FOREIGN KEY (rider_id) REFERENCES riders(rider_id);

ALTER TABLE daily_operations ADD CONSTRAINT fk_daily_source_group
    FOREIGN KEY (source_group) REFERENCES source_group(group_code);

ALTER TABLE maintenance_events ADD CONSTRAINT fk_maintenance_riders
    FOREIGN KEY (rider_id) REFERENCES riders(rider_id) ON DELETE CASCADE;

ALTER TABLE maintenance_events ADD CONSTRAINT fk_maintenance_event_type
    FOREIGN KEY (maintenance_type) REFERENCES maintenance_type(type_code) ON DELETE SET NULL;

-- Key updates in Oracle: ON UPDATE CASCADE does not exist, so surrogate primary keys are
-- identity values and are never updated. Business codes are stable; if a code must change,
-- update the parent row first inside one transaction and then the child rows explicitly.
-- NO ACTION is written as no ON DELETE clause because Oracle does not support RESTRICT.

PROMPT === Adding unique and check constraints ===

ALTER TABLE riders ADD CONSTRAINT uq_riders_code
    UNIQUE (rider_code) USING INDEX TABLESPACE MOTOTRACK_IDX;

ALTER TABLE source_group ADD CONSTRAINT uq_source_group_name
    UNIQUE (group_name) USING INDEX TABLESPACE MOTOTRACK_IDX;

ALTER TABLE daily_operations ADD CONSTRAINT uq_daily_group_date
    UNIQUE (rider_id, source_group, operating_date)
    USING INDEX TABLESPACE MOTOTRACK_IDX;

ALTER TABLE maintenance_type ADD CONSTRAINT uq_maintenance_type_name
    UNIQUE (type_name) USING INDEX TABLESPACE MOTOTRACK_IDX;

ALTER TABLE source_group ADD CONSTRAINT ck_source_group_phase
    CHECK (study_phase IN ('Baseline', 'Transition'));

ALTER TABLE source_group ADD CONSTRAINT ck_source_group_powertrain
    CHECK (powertrain IN ('Fuel', 'Electric'));

ALTER TABLE source_group ADD CONSTRAINT ck_source_group_role
    CHECK (control_role IN ('Baseline', 'Control', 'Treatment'));

ALTER TABLE source_group ADD CONSTRAINT ck_source_group_dates
    CHECK (end_date >= start_date);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_group_costs CHECK (
    (source_group IN ('BASELINE_FUEL', 'TRANSITION_CONTROL_FUEL')
     AND battery_swap_cost_kes IS NULL AND kwh_charging IS NULL)
    OR
    (source_group = 'TRANSITION_TREATMENT_ELECTRIC'
     AND fuel_cost_kes IS NULL
     AND fuel_unit_cost_kes_per_l IS NULL
     AND fuel_amount_l IS NULL)
);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_distance
    CHECK (distance_km IS NULL OR distance_km >= 0);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_duration
    CHECK (duration_min IS NULL OR duration_min >= 0);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_idle
    CHECK (idle_time_min IS NULL OR idle_time_min >= 0);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_revenue
    CHECK (revenue_kes IS NULL OR revenue_kes >= 0);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_maintenance
    CHECK (maintenance_kes IS NULL OR maintenance_kes >= 0);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_fuel_cost
    CHECK (fuel_cost_kes IS NULL OR fuel_cost_kes >= 0);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_fuel_unit
    CHECK (fuel_unit_cost_kes_per_l IS NULL OR fuel_unit_cost_kes_per_l >= 0);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_fuel_amount
    CHECK (fuel_amount_l IS NULL OR fuel_amount_l >= 0);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_battery_cost
    CHECK (battery_swap_cost_kes IS NULL OR battery_swap_cost_kes >= 0);

ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_kwh
    CHECK (kwh_charging IS NULL OR kwh_charging >= 0);

ALTER TABLE maintenance_events ADD CONSTRAINT ck_maintenance_amount
    CHECK (amount_kes >= 0);

ALTER TABLE maintenance_events ADD CONSTRAINT ck_maintenance_odometer
    CHECK (odometer_km IS NULL OR odometer_km >= 0);

ALTER TABLE audit_log ADD CONSTRAINT ck_audit_action_type
    CHECK (action_type IN ('INSERT', 'UPDATE', 'DELETE'));

PROMPT === Ensuring every project constraint is ENABLED and VALIDATED ===

BEGIN
    FOR c IN (
        SELECT table_name, constraint_name
        FROM user_constraints
        WHERE table_name IN ('RIDERS', 'SOURCE_GROUP', 'DAILY_OPERATIONS',
                             'MAINTENANCE_TYPE', 'MAINTENANCE_EVENTS', 'AUDIT_LOG')
          AND constraint_type IN ('P', 'U', 'R', 'C')
          AND (status <> 'ENABLED' OR validated <> 'VALIDATED')
    ) LOOP
        EXECUTE IMMEDIATE 'ALTER TABLE "' || c.table_name ||
                          '" MODIFY CONSTRAINT "' || c.constraint_name ||
                          '" ENABLE VALIDATE';
    END LOOP;
END;
/

SELECT table_name, constraint_name, constraint_type, status, validated
FROM user_constraints
WHERE table_name IN ('RIDERS', 'SOURCE_GROUP', 'DAILY_OPERATIONS',
                     'MAINTENANCE_TYPE', 'MAINTENANCE_EVENTS', 'AUDIT_LOG')
  AND constraint_name NOT LIKE 'SYS_%'
ORDER BY table_name, constraint_name;

PROMPT MotoTrack constraints created, enabled and validated.
