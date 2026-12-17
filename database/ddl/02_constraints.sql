-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Add named, enabled and validated Phase IV constraints.
-- Run as BLAISE_ADMIN in I_29289_BLAISE_MOTOTRACK_DB after 01_create_tables.sql.

SET DEFINE OFF;
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;

DECLARE
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'I_29289_BLAISE_MOTOTRACK_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20032,
            'Connect to I_29289_BLAISE_MOTOTRACK_DB before adding constraints.');
    END IF;
END;
/

ALTER TABLE riders MODIFY (
    rider_id CONSTRAINT nn_riders_id NOT NULL,
    rider_code CONSTRAINT nn_riders_code NOT NULL,
    created_at CONSTRAINT nn_riders_created_at NOT NULL
);
ALTER TABLE riders ADD CONSTRAINT pk_riders
    PRIMARY KEY (rider_id) USING INDEX TABLESPACE mototrack_idx ENABLE VALIDATE;
ALTER TABLE riders ADD CONSTRAINT uq_riders_code
    UNIQUE (rider_code) USING INDEX TABLESPACE mototrack_idx ENABLE VALIDATE;

ALTER TABLE source_group MODIFY (
    group_code CONSTRAINT nn_source_group_code NOT NULL,
    group_name CONSTRAINT nn_source_group_name NOT NULL,
    study_phase CONSTRAINT nn_source_group_phase NOT NULL,
    powertrain CONSTRAINT nn_source_group_powertrain NOT NULL,
    control_role CONSTRAINT nn_source_group_role NOT NULL,
    start_date CONSTRAINT nn_source_group_start_date NOT NULL,
    end_date CONSTRAINT nn_source_group_end_date NOT NULL
);
ALTER TABLE source_group ADD CONSTRAINT pk_source_group
    PRIMARY KEY (group_code) USING INDEX TABLESPACE mototrack_idx ENABLE VALIDATE;
ALTER TABLE source_group ADD CONSTRAINT uq_source_group_name
    UNIQUE (group_name) USING INDEX TABLESPACE mototrack_idx ENABLE VALIDATE;
ALTER TABLE source_group ADD CONSTRAINT ck_source_group_phase
    CHECK (study_phase IN ('Baseline', 'Transition')) ENABLE VALIDATE;
ALTER TABLE source_group ADD CONSTRAINT ck_source_group_powertrain
    CHECK (powertrain IN ('Fuel', 'Electric')) ENABLE VALIDATE;
ALTER TABLE source_group ADD CONSTRAINT ck_source_group_role
    CHECK (control_role IN ('Baseline', 'Control', 'Treatment')) ENABLE VALIDATE;
ALTER TABLE source_group ADD CONSTRAINT ck_source_group_dates
    CHECK (end_date >= start_date) ENABLE VALIDATE;

ALTER TABLE maintenance_type MODIFY (
    type_code CONSTRAINT nn_maintenance_type_code NOT NULL,
    type_name CONSTRAINT nn_maintenance_type_name NOT NULL
);
ALTER TABLE maintenance_type ADD CONSTRAINT pk_maintenance_type
    PRIMARY KEY (type_code) USING INDEX TABLESPACE mototrack_idx ENABLE VALIDATE;
ALTER TABLE maintenance_type ADD CONSTRAINT uq_maintenance_type_name
    UNIQUE (type_name) USING INDEX TABLESPACE mototrack_idx ENABLE VALIDATE;

ALTER TABLE daily_operations MODIFY (
    daily_id CONSTRAINT nn_daily_id NOT NULL,
    rider_id CONSTRAINT nn_daily_rider_id NOT NULL,
    source_group CONSTRAINT nn_daily_source_group NOT NULL,
    operating_date CONSTRAINT nn_daily_operating_date NOT NULL,
    created_at CONSTRAINT nn_daily_created_at NOT NULL
);
ALTER TABLE daily_operations ADD CONSTRAINT pk_daily_operations
    PRIMARY KEY (daily_id) USING INDEX TABLESPACE mototrack_idx ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT uq_daily_group_date
    UNIQUE (rider_id, source_group, operating_date)
    USING INDEX TABLESPACE mototrack_idx ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT fk_daily_riders
    FOREIGN KEY (rider_id) REFERENCES riders (rider_id) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT fk_daily_source_group
    FOREIGN KEY (source_group) REFERENCES source_group (group_code) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_distance
    CHECK (distance_km >= 0) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_duration
    CHECK (duration_min >= 0) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_idle
    CHECK (idle_time_min >= 0) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_revenue
    CHECK (revenue_kes >= 0) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_maintenance
    CHECK (maintenance_kes >= 0) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_fuel_cost
    CHECK (fuel_cost_kes >= 0) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_fuel_unit
    CHECK (fuel_unit_cost_kes_per_l >= 0) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_fuel_amount
    CHECK (fuel_amount_l >= 0) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_battery_cost
    CHECK (battery_swap_cost_kes >= 0) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_kwh
    CHECK (kwh_charging >= 0) ENABLE VALIDATE;
ALTER TABLE daily_operations ADD CONSTRAINT ck_daily_group_costs
    CHECK (
        (source_group IN ('BASELINE_FUEL', 'TRANSITION_CONTROL_FUEL')
         AND battery_swap_cost_kes IS NULL
         AND kwh_charging IS NULL)
        OR
        (source_group = 'TRANSITION_TREATMENT_ELECTRIC'
         AND fuel_cost_kes IS NULL
         AND fuel_unit_cost_kes_per_l IS NULL
         AND fuel_amount_l IS NULL)
    ) ENABLE VALIDATE;

ALTER TABLE maintenance_events MODIFY (
    maintenance_event_id CONSTRAINT nn_maintenance_event_id NOT NULL,
    rider_id CONSTRAINT nn_maintenance_rider_id NOT NULL,
    maintenance_date CONSTRAINT nn_maintenance_date NOT NULL,
    amount_kes CONSTRAINT nn_maintenance_amount NOT NULL,
    recorded_at CONSTRAINT nn_maintenance_recorded_at NOT NULL
);
ALTER TABLE maintenance_events ADD CONSTRAINT pk_maintenance_events
    PRIMARY KEY (maintenance_event_id)
    USING INDEX TABLESPACE mototrack_idx ENABLE VALIDATE;
ALTER TABLE maintenance_events ADD CONSTRAINT fk_maintenance_riders
    FOREIGN KEY (rider_id) REFERENCES riders (rider_id)
    ON DELETE CASCADE ENABLE VALIDATE;
ALTER TABLE maintenance_events ADD CONSTRAINT fk_maintenance_event_type
    FOREIGN KEY (maintenance_type) REFERENCES maintenance_type (type_code)
    ON DELETE SET NULL ENABLE VALIDATE;
ALTER TABLE maintenance_events ADD CONSTRAINT ck_maintenance_amount
    CHECK (amount_kes >= 0) ENABLE VALIDATE;
ALTER TABLE maintenance_events ADD CONSTRAINT ck_maintenance_odometer
    CHECK (odometer_km >= 0) ENABLE VALIDATE;

ALTER TABLE audit_log MODIFY (
    audit_id CONSTRAINT nn_audit_id NOT NULL,
    table_name CONSTRAINT nn_audit_table_name NOT NULL,
    action_type CONSTRAINT nn_audit_action_type NOT NULL,
    changed_by CONSTRAINT nn_audit_changed_by NOT NULL,
    changed_at CONSTRAINT nn_audit_changed_at NOT NULL
);
ALTER TABLE audit_log ADD CONSTRAINT pk_audit_log
    PRIMARY KEY (audit_id) USING INDEX TABLESPACE mototrack_idx ENABLE VALIDATE;
ALTER TABLE audit_log ADD CONSTRAINT ck_audit_action_type
    CHECK (action_type IN ('INSERT', 'UPDATE', 'DELETE')) ENABLE VALIDATE;

PROMPT Named Phase IV constraints are enabled and validated.
