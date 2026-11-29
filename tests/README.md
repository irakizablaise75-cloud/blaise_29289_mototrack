# MotoTrack Phase V Test Evidence

Run the test script while connected as `BLAISE_ADMIN` to
`I_29289_BLAISE_MOTOTRACK_DB`:

```text
@tests/01_phase5_package_tests.sql
```

The script records each expected/actual result in
`MOTOTRACK_PHASE5_TEST_LOG` and prints the same records to SQL Developer or
SQL*Plus. A test passes only when `PASSED = 'Y'`. The recorded run is in
`tests/results/`.

Coverage:

- Normal: register-free rider setup, daily operation, maintenance, `IN OUT` update, all five functions and bulk snapshot.
- Edge: unknown rider validation, zero amounts, incomplete financial day, duplicate rider/group/date and empty snapshot date.
- Invalid: null rider, negative revenue, negative maintenance, invalid source group, missing rider, missing daily row and invalid snapshot group.
- Rollback: `SAVEPOINT phase5_normal_start` proves the normal test rider count changes from 1 to 0; `SAVEPOINT phase5_edge_start` removes all edge test rows.

To recapture evidence, open a numbered script in `tests/evidence/` in SQL Developer and run it with **F5** after the test script. Each script uses `project_root` for absolute spool and nested-script paths; update that definition if the repository is moved. It spools to `tests/results/`; the PDB name appears with the evidence as a result column, a report title, or inline in cursor output.
