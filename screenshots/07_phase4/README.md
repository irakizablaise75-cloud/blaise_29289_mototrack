# Phase IV Screenshot Evidence

Capture one or more screenshots for every Phase IV test and save them in this folder.
Every screenshot must clearly show the PDB name:

`I_29289_BLAISE_MOTOTRACK_DB`

## Required evidence

| Evidence | Suggested file name |
|---|---|
| Tables and constraint creation | `01_tables_and_constraints.png` |
| SQL*Loader staging counts | `02_staging_counts.png` |
| Cleaning and change counts | `03_cleaning_counts.png` |
| Normalized load reconciliation | `04_normalized_load.png` |
| Before index execution plan | `05_execution_plan_before.png` |
| After index execution plan | `06_execution_plan_after.png` |
| Named indexes and tablespaces | `07_indexes.png` |
| Reporting views | `08_views.png` |
| Constraint rejection tests | `09_constraint_tests.png` |
| CASCADE, SET NULL and NO ACTION tests | `10_referential_actions.png` |
| Row counts, orphans and constraint status | `11_validation.png` |
| Join, GROUP BY, subquery and view queries | `12_test_queries.png` |

Run the scripts while connected as `BLAISE_ADMIN` to the PDB. If a script output contains
`I_29289_BLAISE_MOTOTRACK_DB`, the PDB-name requirement is visibly satisfied.

The execution-plan evidence was captured from `database/ddl/03_indexes.sql`, which drops the
project indexes before the BEFORE plan so the comparison works on repeated runs. The BEFORE
plan is `TABLE ACCESS FULL` (plan hash `4155330671`, cost 11); the AFTER plan is
`INDEX RANGE SCAN` on `IDX_DAILY_SOURCE_GROUP` (plan hash `2110853513`, cost 3). Re-run
`03_indexes.sql` to refresh both screenshots if the schema or data changes.

The submitted view scripts use the required `VW_` prefix. If `08_views.png` or
`12_test_queries.png` was captured before the views were renamed from `V_` to `VW_`,
re-run `database/ddl/04_views.sql` and `queries/test_queries.sql` and recapture those two screenshots.
