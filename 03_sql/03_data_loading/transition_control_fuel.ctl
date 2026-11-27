-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: SQL*Loader control for the transition control fuel daily CSV.

LOAD DATA
OPTIONS (SKIP=1)
CHARACTERSET UTF8
INFILE 'data/raw/daily_data/transition-control-fuel-motorcycle-daily-data.csv'
BADFILE 'transition_control_fuel.bad'
DISCARDFILE 'transition_control_fuel.dsc'
APPEND
INTO TABLE stg_daily_transition_fuel
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    rider_code               CHAR(50),
    operating_date           CHAR(30),
    distance_km              CHAR(50),
    duration_min             CHAR(50),
    idle_time_min            CHAR(50),
    revenue_kes              CHAR(50),
    maintenance_kes          CHAR(50),
    fuel_cost_kes            CHAR(50),
    fuel_unit_cost_kes_per_l CHAR(50),
    fuel_amount_l            CHAR(50)
)
