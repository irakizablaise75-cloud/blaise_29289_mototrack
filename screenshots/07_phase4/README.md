# Phase IV Evidence

Phase IV evidence is kept as scripts, query output and two view-test PNG screenshots. Run the scripts while connected as `BLAISE_ADMIN` to `I_29289_BLAISE_MOTOTRACK_DB`; the output shows the PDB name.

| Evidence | Script |
| --- | --- |
| Tables, named constraints and indexes | `database/ddl/01_create_tables.sql`, `02_constraints.sql`, `03_indexes.sql` |
| Before/after execution plan | `database/ddl/03_indexes.sql` |
| Reporting, summary and protected views | `database/ddl/04_views.sql`, `queries/test_queries.sql`, `08_views.png` and `12_test_queries.png` |
| Staging import, cleaning and normalized load | `database/dml/05_staging_load.sql`, `06_clean.sql`, `07_load_tables.sql` |
| Constraint rejection tests | `database/tests/08_constraint_tests.sql` |
| CASCADE, SET NULL and NO ACTION demonstrations | `database/tests/09_cascade_tests.sql` |
| Row counts, orphans, joins, `GROUP BY` and subqueries | `database/tests/10_validation.sql` and `queries/test_queries.sql` |

The execution-plan evidence comes from `database/ddl/03_indexes.sql`, which drops the project indexes before the BEFORE plan so the comparison works on repeated runs. The BEFORE plan is `TABLE ACCESS FULL` (plan hash `4155330671`, cost 11); the AFTER plan is `INDEX RANGE SCAN` on `IDX_DAILY_SOURCE_GROUP` (plan hash `2110853513`, cost 3).
