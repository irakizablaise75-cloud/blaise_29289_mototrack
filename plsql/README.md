# MotoTrack Phase V - PL/SQL Design Answers

**Name:** Irakiza Blaise
**Student ID:** 29289
**Group:** I
**Project:** MotoTrack

## 1. Business problems and database location

- `prc_add_daily_operation` inserts one rider/day/source-group record and returns its generated key. It belongs in the database because the unique rider/group/date rule, source-group lookup and amount checks must be enforced at the write boundary.
- `prc_record_maintenance` records a maintenance event and returns its generated key. It belongs in the database because rider and maintenance-type lookups must be shared by every application.
- `prc_update_daily_financials` updates a day's revenue, maintenance and applicable energy cost through `IN OUT` parameters. It keeps financial updates in the database so the audit trigger and powertrain rules apply consistently.
- `prc_build_profit_snapshot` bulk-reads complete rows for one source group and operating date, then bulk-inserts snapshot rows. It belongs in the database so the read, calculation and batch write stay one server-side operation.
- `prc_print_rider_summary` uses an explicit cursor to print one rider's day-level summary. It belongs in the database because the profit rule must not be reimplemented in a reporting client.
- `fn_calculate_daily_profit` calculates one financially complete day's revenue minus maintenance and fuel or battery cost.
- `fn_calculate_rider_profit` calculates a rider's profit over complete days.
- `fn_get_complete_day_count` counts financially complete rows for validation and reporting.
- `fn_is_rider_code_valid` validates that a rider code exists and returns `Y` or `N`.
- `fn_get_snapshot_total` totals snapshot profit for a rider and source group.

The package owns the five procedures and five functions. The numbered standalone scripts are thin wrappers that expose the packaged logic for direct execution; they are not extra business rules. `prc_print_rider_summary` uses package-qualified function calls, so compile order cannot break it.

## 2. Surviving column type or size changes

Public parameters use `%TYPE` for rider codes, operational values and keys where the parameter maps directly to a table column. Summary record fields also use `%TYPE`. SQL arithmetic uses the underlying `NUMBER` columns instead of fixed-width result variables, so a wider rider code or larger money value is not silently truncated by an application constant. Package variables use `VARCHAR2` only for normalized codes and status text, with sizes based on project columns.

## 3. Future values and avoidable hard coding

Source-group names and maintenance-type names are seeded lookup rows. No source-group code is written into the profit logic: each calculation joins `SOURCE_GROUP` and reads `POWERTRAIN`, so a new fuel or electric group works after its lookup row is inserted. A new powertrain category is added in the lookup data and interpreted through the same `UPPER(TRIM(powertrain)) = 'ELECTRIC'` comparison, which is isolated in the package. Test rider codes are confined to the test script, and the PDB/user names are documented in the run instructions rather than embedded in business logic.

## 4. Oracle errors and user messages

- Missing rider: converted to `e_rider_not_found` and raised as `ORA-20013` with `Rider code was not found.`
- Invalid source group: converted to `e_invalid_source_group` and raised as `ORA-20014`.
- Negative revenue or maintenance: converted to `e_invalid_amount` and raised as `ORA-20015` or `ORA-20020`.
- Duplicate daily row: `DUP_VAL_ON_INDEX` becomes `ORA-20016`.
- Invalid data type or size: `VALUE_ERROR` becomes `ORA-20017`.
- Missing date, maintenance type, daily row, snapshot date or rider ID: raised as `ORA-20012`, `ORA-20018`, `ORA-20019`, `ORA-20021`, `ORA-20023` or `ORA-20025`.
- Unexpected Oracle errors: caught once in each subprogram and re-raised as `ORA-20099` with the original error text. Standalone wrappers re-raise application errors in the `ORA-20000` to `ORA-20999` range unchanged, so users see the specific message.

## 5. Transaction ownership

Procedures do not issue `COMMIT`. The calling program owns the transaction, allowing a procedure call to be combined with related DML and then committed or rolled back as one unit. `prc_build_profit_snapshot` performs delete plus `FORALL` inserts as one logical operation; the caller commits or rolls back the complete operation. The tests use `SAVEPOINT phase5_normal_start` and `SAVEPOINT phase5_edge_start`, then `ROLLBACK TO` to prove that test data leaves no residue while the test log rows are retained. The test script commits only after every assertion has been recorded.

## 6. Window-function decisions

- Rider profit ranking identifies the highest-performing riders inside each source group.
- Lag/lead compares a rider's daily profit with the previous or next recorded day, helping managers investigate sudden changes.
- Running totals show cumulative profit across operating days for trend decisions.
- Profit-per-distance quartiles separate high profit from high utilization.
- Daily fleet totals show whether the count of complete rider-days is growing or shrinking before data-quality or staffing decisions are made.

## 7. Compilation proof

Run `plsql/run_phase5.sql` as `BLAISE_ADMIN` in `I_29289_BLAISE_MOTOTRACK_DB`. It uses `WHENEVER SQLERROR EXIT FAILURE`, prints the current PDB and prints two final queries: one listing all Phase V objects in `USER_OBJECTS` and one listing rows in `USER_ERRORS`. Every object must be `VALID` and the error query must return no rows. The evidence script uses `ALL_OBJECTS` filtered by `CURRENT_SCHEMA`, so it also proves ownership when run with elevated privileges. The captured output is in `tests/results/01_object_compilation.txt`.

## 8. Naming convention

- Procedures use `prc_` and functions use `fn_` with lower-case descriptive names.
- The package is `pkg_mototrack_phase5`; private helpers are `fn_private_`.
- Parameters use `p_`, local variables use `v_`, collection types use `t_`, cursors use `c_`, user-defined exceptions use `e_` and test savepoints use `phase5_<case>_start`.
- Scripts are numbered in dependency order.

The convention makes object type and purpose obvious in SQL, PL/SQL and package qualification, and prevents parameter, local variable and column names from being confused.
