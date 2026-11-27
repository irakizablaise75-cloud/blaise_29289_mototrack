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
