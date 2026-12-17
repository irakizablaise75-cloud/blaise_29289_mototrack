-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Map the transition electric CSV into its text staging table.

OPTIONS (SKIP=1, ERRORS=0)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data\raw\daily_data\transition-treatment-electric-motorcycle-daily-data.csv'
APPEND
INTO TABLE stg_daily_transition_electric
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    rider_code             CHAR(50),
    operating_date         CHAR(30),
    distance_km            CHAR(50),
    duration_min           CHAR(50),
    idle_time_min          CHAR(50),
    revenue_kes            CHAR(50),
    maintenance_kes        CHAR(50),
    battery_swap_cost_kes  CHAR(50),
    kwh_charging           CHAR(50)
)
