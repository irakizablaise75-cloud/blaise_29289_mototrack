# Final Submission Checklist

- [x] Topic availability checked and topic accepted by instructor.
- [x] GitHub repository created with correct naming convention.
- [x] README completed with name, student ID, problem, objectives, dataset, innovation and references.
- [x] Six credible research sources personally read and logged.
- [x] Dataset citation, authors, version and licence verified from Mendeley record.
- [x] Phase 0 proposal completed and formatted to course requirements.
- [x] Phase 0 presentation prepared and pushed to GitHub.
- [x] Phase 0 README, research log and proposal pushed to GitHub.
- [ ] Human evidence pending: registration date and proposal email proof in `docs/proposal/phase0_submission_evidence.md`.
- [x] Phase I diagram and explanation completed independently by student (AI prohibited); deliverables are in `docs/business_process/`.
- [x] Phase II data sourcing, dataset card, normalization, ERD and data dictionary completed (`data/raw/`, `data/dataset_card.md`, `docs/design/`).
- [x] Phase III Oracle PDB created and tested.
- [x] Phase IV tables, constraints and data loading tested. Scripts, ERD, data dictionary, loading controls and test queries are in place.
- [x] Phase V required PL/SQL features implemented and demonstrated (`plsql/`, `tests/`, `tests/results/`).
- [x] Phase VI triggers, business restrictions and audit logs implemented; run `plsql/run_phase6.sql` and `tests/02_phase6_security_tests.sql`.
- [ ] Human evidence pending: final instructor confirmation and live classroom demonstration. Power BI source, documentation and available visual screenshots are prepared in `innovation/`.
- [x] Phase III screenshots and Phase IV script/test evidence added, including ten clearly named Phase IV screenshots.

### Phase III Evidence Map

| Requirement | Evidence |
| --- | --- |
| PDB created and open | `screenshots/01_pdb_creation/01_pdb_created.png`; `screenshots/06_verification/01_pdb_open.png` |
| PDB admin user | `screenshots/02_pdb_admin/02_admin_connection.png` |
| Data, index and temporary tablespaces | `screenshots/03_tablespaces/03_tablespaces_page.png`; `screenshots/06_verification/03_tablespace_files.png` |
| Archive log mode | `screenshots/04_archive_logging/04_archive_log_mode.png` |
| EM Express HTTPS port 5589 | `screenshots/05_em_express/05_https_port_5589.png`; `screenshots/05_em_express/05_em_express_tablespaces.png` |
| Verification of PDB, admin and tablespaces | `screenshots/06_verification/` |

### Phase IV Evidence Map

| Requirement | Evidence to capture |
| --- | --- |
| Final ERD with PK, FK, UQ, CK and delete rules | `docs/design/erd.png` and `docs/design/erd.svg` |
| Physical data dictionary with all column rules and FK decisions | `docs/design/data_dictionary.md` |
| Tables, named constraints and indexes | `database/ddl/01_create_tables.sql`, `02_constraints.sql`, `03_indexes.sql`; `screenshots/07_phase4/01_tables_and_constraints.png` and `07_constraint_status.png` |
| Before/after execution plan with one-line index justifications | `database/ddl/03_indexes.sql` output |
| Reporting, summary and protected views | `database/ddl/04_views.sql`, `queries/test_queries.sql`, `screenshots/07_phase4/09_views.png` and `10_view_test_queries.png` |
| Staging import, cleaning counts and normalized load | `database/dml/05_staging_load.sql`, `06_clean.sql`, `07_load_tables.sql`; `screenshots/07_phase4/03_staging_load_counts.png`, `04_cleaning_counts.png` and `05_normalized_row_counts.png` |
| Constraint rejection tests with Oracle messages | Output of `database/tests/08_constraint_tests.sql` |
| CASCADE, SET NULL and NO ACTION demonstrations | `database/tests/09_cascade_tests.sql`; `screenshots/07_phase4/02_foreign_key_delete_rules.png` |
| Row counts, orphans, joins, `GROUP BY` and subqueries | `database/tests/10_validation.sql`, `queries/test_queries.sql`; `screenshots/07_phase4/06_validation_checks.png`, `08_group_summary.png` and `10_view_test_queries.png` |
| PDB name visible in test output | Run every Phase IV test script while connected to `I_29289_BLAISE_MOTOTRACK_DB` |

### Phase V Evidence Map

| Requirement | Evidence |
| --- | --- |
| Design answers | `plsql/README.md` |
| Procedures, functions and package | `plsql/packages/`, `plsql/procedures/`, `plsql/functions/` |
| Explicit cursor and bulk processing | `plsql/procedures/05_prc_print_rider_summary.sql`; `plsql/packages/02_pkg_mototrack_phase5_body.sql` |
| Window-function analyses | `plsql/analytics/01` through `05` |
| Normal, edge, invalid and rollback tests | `tests/01_phase5_package_tests.sql`; `tests/results/` |
| Text evidence with PDB name | `tests/results/` |

- [x] Final documentation and presentation completed. Power BI guide, pipeline and final 10-slide presentation are prepared.
- [x] All required Phase IV code committed to GitHub.
- [ ] Original `03_sql/` working scripts and root PDFs are corrected but not staged for commit.
