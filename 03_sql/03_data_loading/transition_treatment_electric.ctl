-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: SQL*Loader control for the transition treatment electric daily CSV.

LOAD DATA
OPTIONS (SKIP=1)
CHARACTERSET UTF8
INFILE 'data/raw/daily_data/transition-treatment-electric-motorcycle-daily-data.csv'
BADFILE 'transition_treatment_electric.bad'
DISCARDFILE 'transition_treatment_electric.dsc'
APPEND
INTO TABLE stg_daily_transition_electric
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    rider_code              CHAR(50),
    operating_date          CHAR(30),
    distance_km             CHAR(50),
    duration_min            CHAR(50),
    idle_time_min           CHAR(50),
    revenue_kes             CHAR(50),
    maintenance_kes         CHAR(50),
    battery_swap_cost_kes   CHAR(50),
    kwh_charging            CHAR(50)
)
