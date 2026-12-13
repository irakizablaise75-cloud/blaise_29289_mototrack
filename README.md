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
- `AUDIT_LOG` — standalone audit table used by the original `03_sql/` audit trigger
- `STG_DAILY_BASELINE_FUEL`, `STG_DAILY_TRANSITION_FUEL`, `STG_DAILY_TRANSITION_ELECTRIC` — staging tables for the three source CSVs

## PL/SQL Features

The original working set under `03_sql/` also contains these PL/SQL objects; they are not required by the Phase IV exam folder layout:

- Package `PKG_MOTOTRACK` with procedures, functions, a cursor, a record type, custom exceptions, and error handling (`03_sql/04_packages/`)
- Functions `calculate_profit` and `get_total_profit`
- Audit trigger `TRG_DAILY_OPERATIONS_AUDIT` (`03_sql/05_triggers/`)
- SQL views `VW_DAILY_PERFORMANCE`, `VW_RIDER_SUMMARY`, `VW_DAILY_TOTALS`, `VW_MAINTENANCE_SUMMARY` (submission copy in `database/ddl/04_views.sql`)
- Validation and demonstration queries under `03_sql/07_tests/` and `database/tests/`

## Phase III — Database Creation

The Phase III submission files are at the repository root, in the exact locations required by the course:

- `database/setup/` — numbered scripts `01_create_pdb.sql` through `05_verify.sql`
- `screenshots/` — EM Express and query-output evidence, organized by task

Run the scripts in order using SQL*Plus or SQL Developer's script runner, with the connection and privileges specified in each script. Connect directly to the CDB root as SYSDBA to run `04_archive_log.sql`; it reports the current archive mode and does not change it. Do not enable ARCHIVELOG on the shared lab server. The PDB is `I_29289_BLAISE_MOTOTRACK_DB` and its administrator is `BLAISE_ADMIN`.

## Phase IV — Tables, Data Loading and Validation

The Phase IV submission follows the exam folder layout: `database/ddl/`, `database/dml/`, `database/tests/` and `queries/`. Use a clean project schema created by the Phase III scripts in `database/setup/`, then connect as `BLAISE_ADMIN` to `I_29289_BLAISE_MOTOTRACK_DB`.

Run `database/prepare_phase4.sql` first in SQL Developer. It creates the core and staging tables and applies the constraints. Only after it succeeds, import the three original daily CSVs from `data/raw/daily_data/` into their matching staging tables. In SQL Developer, map source `user_id` to `rider_code` and `date` to `operating_date`. The supplied SQL*Loader control files use `OPTIONS (SKIP=1)` so the CSV header is not imported. Never modify the source files.

Run SQL*Loader from the repository root with the project administrator:

```text
sqlldr BLAISE_ADMIN@I_29289_BLAISE_MOTOTRACK_DB control=03_sql/03_data_loading/baseline_fuel.ctl log=baseline_fuel.log
sqlldr BLAISE_ADMIN@I_29289_BLAISE_MOTOTRACK_DB control=03_sql/03_data_loading/transition_control_fuel.ctl log=transition_control_fuel.log
sqlldr BLAISE_ADMIN@I_29289_BLAISE_MOTOTRACK_DB control=03_sql/03_data_loading/transition_treatment_electric.ctl log=transition_treatment_electric.log
```

After all three imports succeed, run `database/run_phase4.sql` from the repository root. It does not recreate the tables. Alternatively, run the post-import scripts in this order:

| Order | Script | Purpose |
|---|---|---|
| 1 | `database/dml/05_staging_load.sql` | Staging import verification and counts |
| 2 | `database/dml/06_clean.sql` | Trim, normalize, deduplicate and report every changed row count |
| 3 | `database/dml/07_load_tables.sql` | Parent rows first, then re-runnable daily fact upsert |
| 4 | `database/ddl/03_indexes.sql` | Indexes in `MOTOTRACK_IDX` and before/after execution plans |
| 5 | `database/ddl/04_views.sql` | Reporting, summary and protected read-only views |
| 6 | `database/tests/08_constraint_tests.sql` | Rejection test for each constraint type with Oracle error messages |
| 7 | `database/tests/09_cascade_tests.sql` | CASCADE, SET NULL and NO ACTION demonstrations |
| 8 | `database/tests/10_validation.sql` | Row counts, orphans, constraint status and report checks |
| 9 | `queries/test_queries.sql` | Join, `GROUP BY`, subquery and view tests |

The earlier scripts under `03_sql/` remain as the original Phase IV working set, but now use the same student headers, named constraints, tablespaces and read-only views as the submission copies; the `database/` and `queries/` folders are the copies required by the exam. The normalized load is re-runnable after the staging data is imported. Before re-importing any CSV, truncate its matching staging table to avoid appending duplicate staging rows. Expected results are 1,480 baseline rows, 1,150 transition-control rows, 88 electric rows, 119 riders and 2,718 daily rows.

Run the script output, constraint status, referential-action tests, execution plans and view queries while connected to the PDB; the output shows the PDB name. `screenshots/07_phase4/` contains ten clearly named, numbered screenshots from `01_tables_and_constraints.png` through `10_view_test_queries.png`, and its README maps each file to the evidence it proves. The design evidence is `docs/design/erd.png`, `docs/design/erd.svg` and the updated `docs/design/data_dictionary.md`.

## Phase V — PL/SQL Development

The Phase V submission follows the exam folder layout: `plsql/README.md`, `plsql/procedures/`, `plsql/functions/`, `plsql/packages/`, `plsql/analytics/`, `tests/` and `screenshots/08_phase5/`. Connect as `BLAISE_ADMIN` to `I_29289_BLAISE_MOTOTRACK_DB` and run `@plsql/run_phase5.sql` from the repository root. It creates the support tables, compiles the package and the five standalone procedures and five standalone functions in dependency order, then prints object status and compilation errors.

Run `@tests/01_phase5_package_tests.sql` next; it records normal, edge, invalid and rollback results in `MOTOTRACK_PHASE5_TEST_LOG`. Run the numbered scripts in `tests/evidence/` to spool the recorded results and window-function output to `tests/results/`; each log shows the PDB name. Design answers are in `plsql/README.md`.

## Phase VI — Advanced Programming and Auditing

Run `@plsql/run_phase6.sql` as `BLAISE_ADMIN` to create the holidays table,
security audit table, restriction function, audit procedure, simple triggers
and the compound trigger. Then run `@tests/02_phase6_security_tests.sql` and
`@queries/phase6_audit_queries.sql` to demonstrate denials and audit entries.

If the database administrator allows role creation, run
`@plsql/triggers/04_security_roles.sql`. Use `trace/run_phase6_trace.sql` and
`trace/TKPROF_README.txt` to create and format two trace transactions.
The report is in `docs/phase6_report.md` and `docs/phase6_report.pdf`.

## Innovation

MotoTrack uses Microsoft Power BI as its analytics innovation. Power BI reads the
Oracle reporting views and presents KPIs, daily revenue and cost trends,
profitability, and comparisons between fuel and electric groups. The business
rules remain in Oracle PL/SQL and the Phase VI triggers continue to protect
business tables even when Power BI data is refreshed.

Build steps, the data model, every DAX measure and the live-demo script are in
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
├── database/
│   ├── setup/
│   │   ├── 01_create_pdb.sql
│   │   ├── 02_create_user.sql
│   │   ├── 03_tablespaces.sql
│   │   ├── 04_archive_log.sql
│   │   └── 05_verify.sql
│   ├── ddl/
│   │   ├── 01_create_tables.sql
│   │   ├── 02_constraints.sql
│   │   ├── 03_indexes.sql
│   │   └── 04_views.sql
│   ├── dml/
│   │   ├── 05_staging_load.sql
│   │   ├── 06_clean.sql
│   │   └── 07_load_tables.sql
│   ├── tests/
│   │   ├── 08_constraint_tests.sql
│   │   ├── 09_cascade_tests.sql
│   │   └── 10_validation.sql
│   ├── prepare_phase4.sql
│   └── run_phase4.sql
├── queries/
│   └── test_queries.sql
├── screenshots/
│   ├── 01_pdb_creation/
│   ├── 02_pdb_admin/
│   ├── 03_tablespaces/
│   ├── 04_archive_logging/
│   ├── 05_em_express/
│   ├── 06_verification/
│   ├── 07_phase4/                    (ten numbered screenshots and evidence map)
│   └── 08_phase5/                    (Phase V evidence map; logs are in tests/results/)
├── plsql/
│   ├── README.md
│   ├── run_phase5.sql
│   ├── procedures/                   (five numbered standalone wrappers)
│   ├── functions/                    (five numbered standalone wrappers)
│   ├── packages/                     (support tables, spec and body)
│   └── analytics/                    (five window-function analyses)
├── tests/
│   ├── README.md
│   ├── 01_phase5_package_tests.sql
│   ├── evidence/                     (numbered spool scripts)
│   └── results/                      (recorded SQL*Plus output)
├── data/
│   ├── dataset_card.md
│   ├── original/
│   │   └── daily_data/                   (source copy and README for provenance)
│   └── raw/
│       └── daily_data/                   (source README and three CSV load inputs)
├── innovation/
│   ├── README.md
│   ├── MototrackOracleViews.pq
│   └── screenshots/
└── docs/
    ├── research/
    │   └── research_log.md
    ├── proposal/
    │   └── proposal.md
    ├── business_process/
    │   └── README.md
    ├── pipeline/
    │   ├── data_pipeline.svg
    │   └── data_pipeline.png
    ├── design/
    │   ├── normalization.md
    │   ├── data_dictionary.md
    │   ├── erd.svg
    │   ├── erd.png
    │   └── phase_ii_checklist.md
    └── presentation/
        ├── MotoTrack_Phase0_Presentation.pptx
        ├── I_29289_Irakiza_MotoTrack_presentation.pptx
        └── GrpI_29289_Irakiza_MotoTrack_presentation.pptx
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
