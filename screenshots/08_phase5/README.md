# Phase V Evidence

Run the numbered scripts in `tests/evidence/` to capture the SQL*Plus logs in
`tests/results/`. Test and report evidence includes the PDB name with its
results; a separate PDB-only query is not sufficient.

| Log | Evidence |
| --- | --- |
| `01_object_compilation.txt` | Phase V objects and `VALID` status plus `compilation_errors = 0` |
| `02_normal_package_tests.txt` | Normal procedure and function test result |
| `03_invalid_tests.txt` | Invalid-input Oracle messages |
| `04_rollback_test.txt` | Edge tests and before/after rollback counts |
| `05_explicit_cursor.txt` | Rider summary cursor output |
| `06_window_ranking.txt` | Rider profit ranking |
| `07_window_comparison.txt` | Previous/next daily profit comparison |
| `08_window_running_total.txt` | Running profit total |
| `09_window_efficiency.txt` | Profit-per-kilometre quartiles |
| `10_window_fleet_totals.txt` | Complete-day fleet totals |

## Screenshots

| Screenshot | Evidence |
| --- | --- |
| `01_object_compilation.png` | Compiled Phase V objects and PDB name; see the full object list and error count in the log |
| `02_normal_package_tests.png` | Normal procedure and function test |
| `03_invalid_input_tests.png` | Invalid-input error handling |
| `04_edge_and_rollback_tests.png` | Edge cases and rollback result |
| `05_explicit_cursor_summary.png` | Explicit-cursor rider summary |
| `07_window_comparison.png` | Previous/next daily profit analysis |
| `10_window_fleet_totals.png` | Daily complete-day fleet totals |

The SQL*Plus logs are the complete, searchable test record and show the PDB
name alongside the results.
