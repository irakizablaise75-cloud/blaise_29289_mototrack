# Final Submission Checklist

- [x] Topic availability checked and topic accepted by instructor.
- [x] GitHub repository created with correct naming convention.
- [x] README completed with name, student ID, problem, objectives, dataset, innovation and references.
- [x] Six credible research sources personally read and logged.
- [x] Dataset citation, authors, version and licence verified from Mendeley record.
- [x] Phase 0 proposal completed and formatted to course requirements.
- [x] Phase 0 presentation prepared and pushed to GitHub.
- [x] Phase 0 README, research log and proposal pushed to GitHub.
- [ ] Registration date and proposal email proof recorded in `docs/proposal/phase0_submission_evidence.md`.
- [ ] Phase I diagram and explanation completed independently by student (AI prohibited) — in progress, not pushed yet.
- [x] Phase II data sourcing, dataset card, normalization, ERD and data dictionary completed (`data/raw/`, `data/dataset_card.md`, `docs/design/`).
- [x] Phase III Oracle PDB created and tested.
- [x] Phase IV tables, constraints and data loading tested. Scripts, ERD, data dictionary, loading controls, test queries and SQL*Plus evidence screenshots are in place.
- [ ] Phase V required PL/SQL features implemented and demonstrated.
- [ ] Phase VI triggers, business restrictions and audit logs tested.
- [ ] Innovation requirement confirmed with instructor and demonstrated.
- [x] Phase III and Phase IV screenshots/test evidence added.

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
| Tables, named constraints and indexes | `database/ddl/01_create_tables.sql`, `02_constraints.sql`, `03_indexes.sql` |
| Before/after execution plan with one-line index justifications | `screenshots/07_phase4/05_execution_plan_before.png`, `06_execution_plan_after.png`, `07_indexes.png` |
| Reporting, summary and protected views | `database/ddl/04_views.sql` and its query output |
| Staging import, cleaning counts and normalized load | `database/dml/05_staging_load.sql`, `06_clean.sql`, `07_load_tables.sql` and log output |
| Constraint rejection tests with Oracle messages | Output of `database/tests/08_constraint_tests.sql` |
| CASCADE, SET NULL and NO ACTION demonstrations | Output of `database/tests/09_cascade_tests.sql` |
| Row counts, orphans, joins, `GROUP BY` and subqueries | Output of `database/tests/10_validation.sql` and `queries/test_queries.sql` |
| Screenshots show the PDB name | Capture the result of every Phase IV test under `screenshots/07_phase4/` with the PDB name visible in the output |

- [ ] Final documentation and presentation completed.
- [x] All required Phase IV code committed to GitHub.
- [ ] Original `03_sql/` working scripts and root PDFs are corrected but not staged for commit.
