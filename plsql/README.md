# MotoTrack Phase V - PL/SQL Design

- **Name:** Irakiza Blaise
- **Student ID:** 29289
- **Group:** I
- **Project:** MotoTrack

## Design questions

### 1. What do the procedures and functions do, and why is the logic in the database?

The database is the shared source of truth for rider, operation, maintenance, and profit rules. Keeping these rules here means every application uses the same checks and calculations.

**Procedures**

- `prc_add_daily_operation` records one rider's activity for one day and returns its new ID. The database checks the rider, group, amounts, and duplicate-day rule.
- `prc_record_maintenance` records a maintenance event and returns its ID. The database checks the rider, maintenance type, date, and amount.
- `prc_update_daily_financials` updates revenue, maintenance, and the correct fuel or battery cost. Its `IN OUT` parameters let the caller supply values and receive the values after the procedure runs.
- `prc_build_profit_snapshot` calculates and saves profit for all complete records in one group on one day. It uses bulk processing to handle many rows together.
- `prc_print_rider_summary` reads and prints a rider's daily results using an explicit cursor.

**Functions**

- `fn_calculate_daily_profit` returns profit for one complete operating day.
- `fn_calculate_rider_profit` returns a rider's total profit across complete days.
- `fn_get_complete_day_count` counts a rider's financially complete days.
- `fn_is_rider_code_valid` checks whether a rider code exists and returns `Y` or `N`.
- `fn_get_snapshot_total` totals saved snapshot profit for a rider and group.

The package contains the shared procedures and functions. Numbered standalone scripts expose the same operations for direct use; they call the package rather than implement separate business rules.

### 2. How does the code handle future column type or size changes?

Parameters that match table columns use `%TYPE`, so they follow the column's type and size if it changes. Calculated money values use `NUMBER` rather than a fixed size copied from an application. This reduces the risk of truncating values after a schema change.

### 3. Which values may change, and how are they kept out of the code?

Source groups and maintenance types are stored in lookup tables and checked there, rather than maintained as lists in each procedure. The package has one shared check that distinguishes electric from fuel powertrains. If the project adds another powertrain type, that shared rule must be updated. Test rider codes appear only in the test script, not in business calculations.

### 4. What errors can occur, and what will a user see?

The procedures and functions turn common problems into clear application errors. Examples include:

- Null rider: `ORA-20010`; rider not found: `ORA-20013`.
- Missing operation date: `ORA-20012`; missing maintenance date: `ORA-20018`.
- Invalid source group: `ORA-20014`; invalid maintenance type: `ORA-20019`.
- Negative revenue: `ORA-20015`; negative maintenance: `ORA-20020`; invalid update amount: `ORA-20022`.
- Duplicate rider, group, and date: `ORA-20016`; invalid value size or type: `ORA-20017`.
- Missing daily record: `ORA-20021`; missing snapshot date: `ORA-20023`; missing rider ID: `ORA-20025`.
- Unexpected database error: `ORA-20099`, with Oracle's original message included.

`fn_is_rider_code_valid` returns `N` for a code that does not exist. The test evidence records the expected and actual error for invalid inputs.

### 5. Where should commits happen?

The calling program should commit or roll back. The procedures do not commit, so a caller can combine related changes and keep them together as one transaction. The snapshot procedure deletes and inserts its rows as one operation; the caller decides whether to keep or undo it. Tests use savepoints and roll back test data, then save the test results.

### 6. What do the window-function results tell the business?

- `01_rider_profit_ranking.sql` ranks riders within each group, helping managers identify high or low profit.
- `02_previous_next_daily_profit.sql` compares a rider's profit with the prior and next recorded day, helping spot changes.
- `03_running_profit_total.sql` shows profit building up over time, helping review longer-term trends.
- `04_profit_efficiency_ntile.sql` places riders into profit-per-kilometre groups, helping compare returns against distance travelled.
- `05_daily_fleet_totals.sql` compares complete rider-day counts between dates, helping identify changes in fleet reporting or activity.

### 7. How is compilation checked?

Run `plsql/run_phase5.sql` as `BLAISE_ADMIN` in `I_29289_BLAISE_MOTOTRACK_DB`. It compiles the package, functions, and procedures, then lists their statuses and any compilation errors. Every program unit should show `VALID`, and the error query should return no rows. The captured check is in `tests/results/01_object_compilation.txt`.

**Important:** The runner recreates the Phase V snapshot and test-log tables. Save any rows you need from those tables before running it again.

### 8. What naming convention is used, and why?

- Procedures start with `prc_`; functions start with `fn_`; the package is `pkg_mototrack_phase5`.
- Parameters start with `p_`; local variables start with `v_`; collection types start with `t_`.
- Cursors start with `c_`; named exceptions start with `e_`; test savepoints use `phase5_<case>_start`.
- Scripts are numbered in the order they should run.

These names help readers tell what each item does and avoid confusing parameters, local variables, and table columns.

## Testing

The answers to the five testing questions, including the test scenarios and recorded results, are in [`tests/README.md`](../tests/README.md) and `tests/results/`.
