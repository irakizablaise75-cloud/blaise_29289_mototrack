# MotoTrack: Motorcycle Taxi Daily Cost and Profit Tracker

**Student:** Irakiza Blaise  
**Student ID:** 29289  
**Group:** I  
**PDB:** `I_29289_BLAISE_MOTOTRACK_DB`  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Instructor:** Eric Maniraguha  
**Institution:** Adventist University of Central Africa (AUCA)  
**Academic year:** 2026–2027
**GitHub repository:** https://github.com/irakizablaise75-cloud/blaise_29289_mototrack

## Repository Structure

```text
blaise_29289_mototrack/
├── README.md
├── data/
│   ├── raw/daily_data/
│   └── dataset_card.md
├── docs/
│   ├── research/research_log.md
│   ├── proposal/
│   ├── business_process/
│   ├── design/normalization.md
│   ├── design/erd.png
│   ├── design/erd.mmd
│   ├── design/data_dictionary.md
│   ├── pipeline/data_pipeline.png
│   ├── presentation/
│   └── phase6_report.pdf
├── database/setup/
│   ├── 01_create_pdb.sql
│   ├── 02_create_user.sql
│   ├── 03_tablespaces.sql
│   ├── 04_archive_log.sql
│   └── 05_verify.sql
├── database/ddl/
├── database/dml/
├── database/tests/
├── plsql/
│   ├── procedures/
│   ├── functions/
│   ├── packages/
│   ├── analytics/
│   └── triggers/
├── queries/
├── tests/
├── trace/
├── innovation/
└── screenshots/ (flat Phase III–VI evidence; innovation remains separate)
```

## Problem Statement

Motorcycle taxi operators often record daily income, fuel costs, and maintenance expenses in separate places, making it difficult to determine daily profitability and compare operating performance. In many cases, the information is not centralized, which limits the ability to monitor revenue, identify unusual expenses, and evaluate the financial performance of each rider or day. MotoTrack addresses this problem by providing a structured database system that stores daily ride and expense information in a clear, organized manner.

## Objectives

The main objective of this project is to design and implement a database system that helps motorcycle taxi operators record daily income, fuel costs, and maintenance expenses.

The specific objectives are to:

1. Store rider and daily operation information in a structured relational database.
2. Keep daily measures separate from event-level maintenance records to improve data quality.
3. Calculate total income, total expenses, and daily profit for each rider and date.
4. Support queries and reports that summarize operational performance.
5. Use SQL and PL/SQL to enforce business rules and generate useful financial outputs.

## Proposed Solution

MotoTrack is implemented as an Oracle database project using SQL and PL/SQL. The system stores rider information, daily operating records, and maintenance events in a normalized relational structure. SQL views analyze daily activity and costs, while PL/SQL packages and functions calculate profit and summarize performance. A trigger writes an audit trail of changes to daily records.

## Data Source

The project uses the daily summary files from a public Mendeley Data dataset:

*Nairobi Motorcycle Transit Comparison Dataset: Fuel vs. Electric Vehicle Performance Tracking (2023)*

- DOI: `10.17632/nv3rkn24zv.1`
- URL: https://doi.org/10.17632/nv3rkn24zv.1
- Licence: CC BY 4.0

The working input is the three original daily CSVs stored in `data/raw/daily_data/`: **2,718 rider-day records across the baseline, transition-control, and transition-electric groups**. The project does not load trip-level CSVs. The daily files include distance, duration, idle time, daily revenue and maintenance, plus fuel or electric energy costs where applicable. See `data/dataset_card.md` for counts, field mappings and NULL handling.

## Database Tables

- `RIDERS` — one row per anonymised rider (`rider_code` unique)
- `SOURCE_GROUP` — study-group lookup (phase, powertrain, control role, date range)
- `DAILY_OPERATIONS` — one row per rider, source group and day (daily activity, revenue and fuel/electric/maintenance measures)
- `MAINTENANCE_TYPE` — maintenance-category lookup
- `MAINTENANCE_EVENTS` — optional event-level maintenance records
- `AUDIT_LOG` — standalone audit table used by the Phase VI audit trigger
- `STG_DAILY_BASELINE_FUEL`, `STG_DAILY_TRANSITION_FUEL`, `STG_DAILY_TRANSITION_ELECTRIC` — staging tables for the three source CSVs

## PL/SQL Features

- Procedures, functions and the `PKG_MOTOTRACK_PHASE5` package under `plsql/`
- Window-function analyses under `plsql/analytics/`
- Audit procedure, restriction function and triggers under `plsql/triggers/`
- Normal, edge, invalid and rollback tests under `tests/`

## Phase III — Database Creation

The Phase III submission files are at the repository root, in the exact locations required by the course:

- `database/setup/` — numbered scripts `01_create_pdb.sql` through `05_verify.sql`
- `screenshots/` — flat, phase-prefixed EM Express and query-output evidence

Run the scripts in order using SQL*Plus or SQL Developer's script runner, with the connection and privileges specified in each script. Connect directly to the CDB root as SYSDBA to run `04_archive_log.sql`; it reports the current archive mode and does not change it. Do not enable ARCHIVELOG on the shared lab server. The PDB is `I_29289_BLAISE_MOTOTRACK_DB` and its administrator is `BLAISE_ADMIN`.

## Phase IV — Tables, Data Loading and Validation

Phase IV now includes runnable schema, loading, cleaning, index, view, constraint
and validation scripts under `database/ddl/`, `database/dml/` and
`database/tests/`. The editable ERD source is `docs/design/erd.mmd`; the rendered
diagram and physical data dictionary are in `docs/design/`.

Run the scripts as `BLAISE_ADMIN` connected to
`I_29289_BLAISE_MOTOTRACK_DB`. Start SQL*Plus from the repository root so the
SQL*Loader control files can find `data/raw/daily_data/`. SQL*Loader must be
installed and available on `PATH`; `05_staging_load.sql` prompts for the
Oracle service alias and SQL*Loader prompts for the password. It writes loader
logs to the operating system temporary directory.

The create-table and constraint scripts are for a fresh Phase IV schema and
should be run once; they do not drop existing tables or data.

Run in this order:

1. `@database/ddl/01_create_tables.sql`
2. `@database/ddl/02_constraints.sql`
3. `@database/dml/05_staging_load.sql`
4. `@database/dml/06_clean.sql`
5. `@database/dml/07_load_tables.sql`
6. `@database/ddl/03_indexes.sql`
7. `@database/ddl/04_views.sql`
8. `@queries/test_queries.sql`
9. `@database/tests/10_validation.sql`

`03_indexes.sql` expects loaded daily rows so its before/after execution-plan
comparison uses the project data. Run the Phase IV constraint and
referential-action tests after Phase VI is installed; they use temporary rows
and a session-scoped non-holiday weekend test clock, then clear the clock.

## Phase V — PL/SQL Development

The Phase V submission follows the exam folder layout: `plsql/README.md`, `plsql/procedures/`, `plsql/functions/`, `plsql/packages/`, `plsql/analytics/`, `tests/` and `screenshots/`. Connect as `BLAISE_ADMIN` to `I_29289_BLAISE_MOTOTRACK_DB` and run `@plsql/run_phase5.sql` from the repository root. It creates the support tables, compiles the package and the five standalone procedures and five standalone functions in dependency order, then prints object status and compilation errors.

Run `@tests/01_phase5_package_tests.sql` next; it records normal, edge, invalid and rollback results in `MOTOTRACK_PHASE5_TEST_LOG`. Run the numbered scripts in `tests/evidence/` to spool the recorded results and window-function output to `tests/results/`; each log shows the PDB name. Design answers are in `plsql/README.md`.

## Phase VI — Advanced Programming and Auditing

Run `@plsql/run_phase6.sql` as `BLAISE_ADMIN` to create the holidays table,
security audit table, restriction function, audit procedure, simple triggers
and the compound trigger. Then run `@tests/02_phase6_security_tests.sql` and
`@queries/phase6_audit_queries.sql` to demonstrate denials and audit entries.
The Phase IV constraint and delete-rule tests can now be run with
`@database/tests/08_constraint_tests.sql` and
`@database/tests/09_cascade_tests.sql`; each temporarily sets the test clock to
a non-holiday weekend so the weekday restrictions do not block its fixture
writes, and clears the clock when it finishes.

If the database administrator allows role creation, run
`@plsql/triggers/04_security_roles.sql`. Use `trace/run_phase6_trace.sql` and
`trace/TKPROF_README.txt` to create and format two trace transactions.
The report is in `docs/phase6_report.pdf`.

## Innovation

MotoTrack uses Microsoft Power BI as its analytics innovation. Power BI reads the
Oracle reporting views and presents KPIs, daily revenue and cost trends,
profitability, and comparisons between fuel and electric groups. The business
rules remain in Oracle PL/SQL and the Phase VI triggers continue to protect
business tables even when Power BI data is refreshed.

Build steps, the data model, DAX measures and the live-demo script are in
[innovation/POWERBI_GUIDE.md](innovation/POWERBI_GUIDE.md). Run
`innovation/sql/00_powerbi_objects.sql` first, then follow the guide. See
[innovation/README.md](innovation/README.md) for the connection, refresh and
security setup.

The innovation is not a substitute for the Oracle database: Power BI is
read-only and uses the reporting views. All inserts and updates are still
validated by the Phase V procedures/functions and protected by the Phase VI
triggers. Use the read-only `MOTOTRACK_REPORT` account for the live dashboard,
and never commit a database password or connection secret.

## Business Process

The Phase I business process was modeled manually in Lucidchart, approved for
the project, and published so it can be viewed with the link below:

- [Published Lucidchart diagram](https://lucid.app/lucidchart/befea37d-26d0-426a-a458-4f6783f43959/view)
- [Business process explanation](docs/business_process/README.md)
- Diagram exports: [PNG](docs/business_process/business_process.png) and
  [PDF](docs/business_process/business_process.pdf)

## Data Pipeline

The complete pipeline is shown in
[docs/pipeline/data_pipeline.png](docs/pipeline/data_pipeline.png):

1. Mendeley raw daily CSV files enter `data/raw/daily_data/`.
2. Dataset quality issues and field mappings are recorded in `data/dataset_card.md`.
3. The source data is normalised to 3NF; the ERD and data dictionary define the physical model.
4. Oracle PDB setup creates the project PDB, administrator and tablespaces.
5. Phase IV staging, cleaning, constraints and normalized loading prepare the fact and lookup tables.
6. Phase V procedures, functions, package logic and window analyses produce financial results.
7. Phase VI triggers enforce weekday and holiday restrictions and write allowed/denied audit attempts.
8. Power BI connects to the read-only reporting views and displays the final results.

## Challenges

- Cleaning inconsistent and incomplete source values required explicit
  mappings, deduplication checks and complete-day calculations rather than
  assuming that every source row was financially usable.
- Normalising rider, group and maintenance data required resolving foreign-key
  relationships and delete policies before loading normalized facts.
- Phase VI date-sensitive tests had to use explicit test dates and rollback
  techniques so weekday, weekend and holiday behavior remained repeatable.
- Autonomous transaction auditing was needed so denied DML could roll back while
  the audit record remained committed.
- TKPROF comparisons involved different queries and cache conditions, so
  conclusions were limited to candidate indexes and further controlled testing.

## Future Work

- Publish the Power BI dashboard to a secure workspace and configure scheduled
  refresh through an approved Oracle gateway.
- Extend the holiday load with a DBA-maintained annual holiday source.
- Add a formal role approval matrix and separate operational and reporting
  database accounts.
- Replace non-production database credentials with Oracle Wallet or secret
  management and row-level Power BI security.
- Add a controlled before-and-after TKPROF test using identical representative
  queries and comparable cache conditions.

## Repository Structure

```text
.
├── README.md
├── data/
│   ├── raw/daily_data/
│   └── dataset_card.md
├── database/
│   ├── setup/
│   │   ├── 01_create_pdb.sql
│   │   ├── 02_create_user.sql
│   │   ├── 03_tablespaces.sql
│   │   ├── 04_archive_log.sql
│   │   └── 05_verify.sql
│   ├── ddl/
│   ├── dml/
│   └── tests/
├── queries/
├── plsql/
│   ├── procedures/
│   ├── functions/
│   ├── packages/
│   ├── analytics/
│   └── triggers/
├── tests/
├── trace/
├── screenshots/ (flat Phase III–VI evidence)
├── innovation/
└── docs/
    ├── research/
    ├── proposal/
    ├── business_process/
    ├── design/
    ├── pipeline/
    ├── presentation/
    └── phase6_report.pdf
```

## Project Scope

This simplified version of MotoTrack focuses on the core database problem:

- tracking riders
- recording daily income, fuel/electric energy and maintenance costs
- comparing baseline and transition groups
- calculating profit on financially complete days, by group and rider
- producing summarized reports

This keeps the project realistic, easy to explain, and manageable within the course requirements.

## References

1. Ampersand Energy. (2025). *Ampersand opens battery network in push for global EV makers*. https://www.ampersand.energy/mediacentre/press-release%3A-ampersand-opens-battery-network-in-push-for-global-ev-makers
2. Kenya National Bureau of Statistics. (2022). *Economic Survey 2022*. Government of Kenya. https://www.knbs.or.ke/reports/2022-economic-survey/
3. Mbutura, A., Kitetu, M., Stratford, H., & Booysen, M. J. (2025). *Nairobi motorcycle transit comparison dataset: Fuel vs. electric vehicle performance tracking (2023)* [Data set]. Mendeley Data. https://doi.org/10.17632/nv3rkn24zv.1
4. Mbutura, A., Manono, S., & Kitetu, M. (2026). From fuel to electric: Mobility patterns and perceptions of commercial motorcycle operators in Nairobi, Kenya, evidence from a before-and-after field study (2023). *African Transport Studies, 4*, 100092. https://doi.org/10.1016/j.aftran.2026.100092
5. Oracle. (2023). *Oracle Database 21c documentation*. Oracle Corporation. https://docs.oracle.com/en/database/oracle/oracle-database/21/
6. Stratford, H., & Booysen, M. J. (2025). The environmental and grid impact of boda boda electrification in Nairobi, Kenya. *World Electric Vehicle Journal, 16*(8), 427. https://doi.org/10.3390/wevj16080427
