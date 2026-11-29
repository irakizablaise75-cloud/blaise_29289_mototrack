# Phase IV Screenshot Evidence

The screenshots below are numbered in submission order. Each shows `I_29289_BLAISE_MOTOTRACK_DB` in the SQL Developer title bar.

| File | Evidence |
| --- | --- |
| `01_tables_and_constraints.png` | Created tables and named constraints |
| `02_foreign_key_delete_rules.png` | Foreign-key decision table with `CASCADE`, `SET NULL` and `NO ACTION` |
| `03_staging_load_counts.png` | SQL*Loader staging counts against expected source rows |
| `04_cleaning_counts.png` | Cleaning counts for missing revenue, maintenance and energy cost |
| `05_normalized_row_counts.png` | Normalized row counts for `DAILY_OPERATIONS`, `RIDERS`, `SOURCE_GROUP` and `MAINTENANCE_TYPE` |
| `06_validation_checks.png` | Validation checks for orphans, duplicate keys and invalid fuel/electric split |
| `07_constraint_status.png` | Enabled and validated constraint status counts |
| `08_group_summary.png` | Source-group daily rows and rider counts |
| `09_views.png` | Reporting, summary and protected `VW_` views |
| `10_view_test_queries.png` | Join, `GROUP BY`, subquery and view test output |

The execution-plan evidence comes from `database/ddl/03_indexes.sql`, which drops the project indexes before the BEFORE plan so the comparison works on repeated runs. The BEFORE plan is `TABLE ACCESS FULL` (plan hash `4155330671`, cost 11); the AFTER plan is `INDEX RANGE SCAN` on `IDX_DAILY_SOURCE_GROUP` (plan hash `2110853513`, cost 3).
