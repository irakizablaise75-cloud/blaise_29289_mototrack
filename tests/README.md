# MotoTrack Phase V - Test Guide

Run the tests as `BLAISE_ADMIN`, connected to
`I_29289_BLAISE_MOTOTRACK_DB`:

```text
@tests/01_phase5_package_tests.sql
```

The script tests all five procedures and all five functions through normal
calls, boundary cases, and invalid inputs. It also checks that test data is
rolled back. The explicit-cursor output is captured separately by
`tests/evidence/05_explicit_cursor.sql`.

## Testing questions and results

### 1. Which normal inputs should succeed?

The normal test adds a rider's daily operation, records maintenance, updates
the financial values, calculates profit, counts complete days, checks a rider
code, and builds and totals a snapshot. The expected profit is 3,900 KES.
The current recorded run passed these checks.

### 2. What happens at the business-rule boundaries?

The edge tests check an unknown rider code, zero amounts, an incomplete
financial day, a duplicate rider/group/date, and a snapshot date with no
matching rows. They confirm that zero is accepted, incomplete profit is
`NULL`, duplicates are rejected, and an empty snapshot inserts zero rows.

### 3. Which invalid inputs must be rejected?

The invalid-input tests check a null rider, negative revenue, negative
maintenance, an invalid source group, a missing rider, a missing daily record,
and an invalid snapshot group. They compare the returned Oracle application
error with the expected error code; examples include `ORA-20010`,
`ORA-20013`, `ORA-20014`, `ORA-20015`, `ORA-20020`, and `ORA-20021`.

### 4. How can a reader compare expected and actual results?

Each test is recorded with its name, expected result, actual result, and a
`PASSED` value in `MOTOTRACK_PHASE5_TEST_LOG`. A test passes only when
`PASSED = 'Y'`. The numbered scripts in `tests/evidence/` save readable
SQL*Plus output in `tests/results/`, including the PDB name. In the current
recorded run, all 15 test checks passed.

### 5. How is rollback verified?

The tests set savepoints before adding test data, then roll back to those
savepoints. One test deliberately tries to add a duplicate daily record after
earlier writes succeed. It records the duplicate error, then proves the
caller's rollback removes the earlier rider and daily rows. The normal case
also shows the test rider count returning from one to zero (`before=1;
after=0`). Test results are saved after rollback so they remain available for
review.

## Evidence files

| File | What it shows |
| --- | --- |
| `01_object_compilation.txt` | Phase V object statuses and compilation-error count |
| `02_normal_package_tests.txt` | Normal procedure and function results |
| `03_invalid_tests.txt` | Expected and actual errors for invalid inputs |
| `04_rollback_test.txt` | Edge-case results and rollback counts |
| `05_explicit_cursor.txt` | Rider summary produced by the explicit cursor |
| `06_window_ranking.txt` | Rider profit ranking |
| `07_window_comparison.txt` | Previous/next daily profit comparison |
| `08_window_running_total.txt` | Cumulative profit |
| `09_window_efficiency.txt` | Profit-per-kilometre quartiles |
| `10_window_fleet_totals.txt` | Complete rider-day totals by date |

To refresh the evidence, run `tests/01_phase5_package_tests.sql` first, then
run the numbered SQL scripts in `tests/evidence/`. Each evidence script
spools its output to `tests/results/`. Update the `project_root` value in
those scripts if the project is moved.
