# MotoTrack Data Dictionary

**Project:** MotoTrack — Motorcycle Taxi Daily Cost and Profit Tracker  
**Student:** Irakiza Blaise (29289)  
**Group:** I<br>
**Course:** INSY 8311 — Database Development with PL/SQL<br>
**Phase:** IV — Tables, Data Loading and Validation

This is the **physical** data dictionary for the Oracle implementation. Phase II documented the logical model; Phase IV adds Oracle data types, sizes, nullability, named constraints, referential actions, indexes and view purposes. All core tables are created in `MOTOTRACK_DATA` and all explicitly created indexes are stored in `MOTOTRACK_IDX`.

## 1. Table purposes and 3NF summary

| Table | Grain / purpose | 3NF justification |
|---|---|---|
| `RIDERS` | One row per anonymised source rider | Stores rider identity once; removes the partial dependency `user_id → rider attributes` |
| `SOURCE_GROUP` | One row per study group | Removes the transitive dependency `group_code → study_phase, powertrain, control_role, start_date, end_date` |
| `DAILY_OPERATIONS` | One row per rider, group and date | Daily facts depend on the full key; powertrain-specific measures are nullable and mutually exclusive |
| `MAINTENANCE_TYPE` | One row per maintenance category | Removes the transitive dependency `type_code → type_name, description` |
| `MAINTENANCE_EVENTS` | Optional manually entered event | Separates event detail from the daily maintenance aggregate |
| `AUDIT_LOG` | One row per daily-row change | Standalone governance table used by the optional original `03_sql/` trigger; no foreign key by design |
| `STG_DAILY_*` | One row per raw CSV record | Text-only load tables; no business constraints so no source row is rejected during import |

### 1.1 Key strategy

| Table | Chosen PK | Type | Why this key | Alternative rejected |
|---|---|---|---|---|
| `RIDERS` | `RIDER_ID` | Surrogate identity | Source codes are anonymised text and can change; child facts stay stable | `RIDER_CODE` as PK would force key updates in child rows |
| `SOURCE_GROUP` | `GROUP_CODE` | Natural/business code | Short, stable code derived from the source file name; no generated value needed | Numeric surrogate would add a lookup without improving clarity |
| `DAILY_OPERATIONS` | `DAILY_ID` | Surrogate identity | One rider/group/day fact is identified by a business key, but a generated key avoids wide foreign keys | `(RIDER_ID, SOURCE_GROUP, OPERATING_DATE)` alone as PK is retained as `UQ` instead |
| `MAINTENANCE_TYPE` | `TYPE_CODE` | Natural/business code | Stable category code such as `OIL` or `TYRE`; readable in reports | Surrogate ID would hide the meaningful category |
| `MAINTENANCE_EVENTS` | `MAINTENANCE_EVENT_ID` | Surrogate identity | Events may share rider and date; a generated key identifies one manually entered event | `(RIDER_ID, MAINTENANCE_DATE)` is not unique enough |
| `AUDIT_LOG` | `AUDIT_ID` | Surrogate identity | Audit rows must remain unique even when the same row changes repeatedly | Combination of table and record key repeats over time |

## 2. Physical columns

### 2.1 `RIDERS`

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `RIDER_ID` | `NUMBER` identity | No | `PK_RIDERS`, `NN_RIDERS_ID` | Surrogate key; generated so source codes never have to be updated |
| `RIDER_CODE` | `VARCHAR2(50)` | No | `UQ_RIDERS_CODE`, `NN_RIDERS_CODE` | Trimmed source `user_id`; unique across the three files |
| `CREATED_AT` | `TIMESTAMP` | No | `DEFAULT SYSTIMESTAMP`, `NN_RIDERS_CREATED_AT` | Records when the rider row was inserted |

### 2.2 `SOURCE_GROUP`

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `GROUP_CODE` | `VARCHAR2(40)` | No | `PK_SOURCE_GROUP`, `NN_SOURCE_GROUP_CODE` | Stable code assigned from the source file name |
| `GROUP_NAME` | `VARCHAR2(60)` | No | `UQ_SOURCE_GROUP_NAME`, `NN_SOURCE_GROUP_NAME` | Human-readable unique label for reports |
| `STUDY_PHASE` | `VARCHAR2(20)` | No | `NN_SOURCE_GROUP_PHASE`, `CK_SOURCE_GROUP_PHASE` | Mandatory; limited to `Baseline` or `Transition` |
| `POWERTRAIN` | `VARCHAR2(20)` | No | `NN_SOURCE_GROUP_POWERTRAIN`, `CK_SOURCE_GROUP_POWERTRAIN` | Mandatory; limited to `Fuel` or `Electric` |
| `CONTROL_ROLE` | `VARCHAR2(20)` | No | `NN_SOURCE_GROUP_ROLE`, `CK_SOURCE_GROUP_ROLE` | Mandatory; limited to `Baseline`, `Control` or `Treatment` |
| `START_DATE` | `DATE` | No | `NN_SOURCE_GROUP_START_DATE`, `CK_SOURCE_GROUP_DATES` | First operating date in the group |
| `END_DATE` | `DATE` | No | `NN_SOURCE_GROUP_END_DATE`, `CK_SOURCE_GROUP_DATES` | Last operating date; must be on or after `START_DATE` |

### 2.3 `DAILY_OPERATIONS`

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `DAILY_ID` | `NUMBER` identity | No | `PK_DAILY_OPERATIONS`, `NN_DAILY_ID` | Surrogate key for one rider/group/day fact |
| `RIDER_ID` | `NUMBER` | No | `FK_DAILY_RIDERS`, `NN_DAILY_RIDER_ID` | Parent rider; NO ACTION protects financial history |
| `SOURCE_GROUP` | `VARCHAR2(40)` | No | `FK_DAILY_SOURCE_GROUP`, `NN_DAILY_SOURCE_GROUP` | Parent study group; NO ACTION keeps group history |
| `OPERATING_DATE` | `DATE` | No | `UQ_DAILY_GROUP_DATE`, `NN_DAILY_OPERATING_DATE` | Source `date` parsed as `YYYY-MM-DD` |
| `DISTANCE_KM` | `NUMBER(12,3)` | Yes | `CK_DAILY_DISTANCE` | Daily distance; blank source stays `NULL` |
| `DURATION_MIN` | `NUMBER(10,2)` | Yes | `CK_DAILY_DURATION` | Daily travel time |
| `IDLE_TIME_MIN` | `NUMBER(10,2)` | Yes | `CK_DAILY_IDLE` | Daily momentary-stop time |
| `REVENUE_KES` | `NUMBER(14,2)` | Yes | `CK_DAILY_REVENUE` | Daily income; never defaulted to zero |
| `MAINTENANCE_KES` | `NUMBER(14,2)` | Yes | `CK_DAILY_MAINTENANCE` | Daily maintenance aggregate, not an event |
| `FUEL_COST_KES` | `NUMBER(14,2)` | Yes | `CK_DAILY_GROUP_COSTS`, `CK_DAILY_FUEL_COST` | Fuel groups only; must be `NULL` for electric rows |
| `FUEL_UNIT_COST_KES_PER_L` | `NUMBER(10,2)` | Yes | `CK_DAILY_GROUP_COSTS`, `CK_DAILY_FUEL_UNIT` | Fuel price per litre; fuel groups only |
| `FUEL_AMOUNT_L` | `NUMBER(12,3)` | Yes | `CK_DAILY_GROUP_COSTS`, `CK_DAILY_FUEL_AMOUNT` | Litres used; fuel groups only |
| `BATTERY_SWAP_COST_KES` | `NUMBER(14,2)` | Yes | `CK_DAILY_GROUP_COSTS`, `CK_DAILY_BATTERY_COST` | Electric group only; must be `NULL` for fuel rows |
| `KWH_CHARGING` | `NUMBER(12,3)` | Yes | `CK_DAILY_GROUP_COSTS`, `CK_DAILY_KWH` | Energy charged; electric group only |
| `CREATED_AT` | `TIMESTAMP` | No | `DEFAULT SYSTIMESTAMP`, `NN_DAILY_CREATED_AT` | Records when the daily row was inserted |

`UQ_DAILY_GROUP_DATE` on `(RIDER_ID, SOURCE_GROUP, OPERATING_DATE)` is the business key. `CK_DAILY_GROUP_COSTS` enforces the mutually exclusive fuel/electric measure sets.

### 2.4 `MAINTENANCE_TYPE`

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `TYPE_CODE` | `VARCHAR2(20)` | No | `PK_MAINTENANCE_TYPE`, `NN_MAINTENANCE_TYPE_CODE` | Short stable category code |
| `TYPE_NAME` | `VARCHAR2(60)` | No | `UQ_MAINTENANCE_TYPE_NAME`, `NN_MAINTENANCE_TYPE_NAME` | Unique readable category name |
| `DESCRIPTION` | `VARCHAR2(200)` | Yes | — | Optional explanation of the category |

### 2.5 `MAINTENANCE_EVENTS`

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `MAINTENANCE_EVENT_ID` | `NUMBER` identity | No | `PK_MAINTENANCE_EVENTS`, `NN_MAINTENANCE_EVENT_ID` | Surrogate key for an optional event |
| `RIDER_ID` | `NUMBER` | No | `FK_MAINTENANCE_RIDERS`, `NN_MAINTENANCE_RIDER_ID` | Parent rider; ON DELETE CASCADE |
| `MAINTENANCE_DATE` | `DATE` | No | `NN_MAINTENANCE_DATE` | Date the event was recorded |
| `MAINTENANCE_TYPE` | `VARCHAR2(20)` | Yes | `FK_MAINTENANCE_EVENT_TYPE` | Parent category; nullable so ON DELETE SET NULL is possible |
| `DESCRIPTION` | `VARCHAR2(500)` | Yes | — | Optional free text |
| `AMOUNT_KES` | `NUMBER(14,2)` | No | `NN_MAINTENANCE_AMOUNT`, `CK_MAINTENANCE_AMOUNT` | Non-negative event cost |
| `ODOMETER_KM` | `NUMBER(12,3)` | Yes | `CK_MAINTENANCE_ODOMETER` | Non-negative when present |
| `RECORDED_AT` | `TIMESTAMP` | No | `DEFAULT SYSTIMESTAMP`, `NN_MAINTENANCE_RECORDED_AT` | Records when the event was entered |

### 2.6 `AUDIT_LOG`

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `AUDIT_ID` | `NUMBER` identity | No | `PK_AUDIT_LOG`, `NN_AUDIT_ID` | Surrogate key for an audit entry |
| `TABLE_NAME` | `VARCHAR2(30)` | No | `NN_AUDIT_TABLE_NAME` | Audited table name |
| `RECORD_KEY` | `VARCHAR2(150)` | Yes | — | Rider, group and date of the changed row |
| `ACTION_TYPE` | `VARCHAR2(10)` | No | `NN_AUDIT_ACTION_TYPE`, `CK_AUDIT_ACTION_TYPE` | Limited to `INSERT`, `UPDATE` or `DELETE` |
| `CHANGED_BY` | `VARCHAR2(128)` | No | `NN_AUDIT_CHANGED_BY` | Session user from `SYS_CONTEXT` |
| `CHANGED_AT` | `TIMESTAMP` | No | `DEFAULT SYSTIMESTAMP`, `NN_AUDIT_CHANGED_AT` | Change time |
| `OLD_SUMMARY` | `VARCHAR2(1000)` | Yes | — | Selected values before the change |
| `NEW_SUMMARY` | `VARCHAR2(1000)` | Yes | — | Selected values after the change |

### 2.7 Staging tables

All staging columns are `VARCHAR2(50)` except `OPERATING_DATE`, which is `VARCHAR2(30)`. They have no constraints, so blank cells and bad values cannot reject a row during import. Every column used by the three staging tables is defined below.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `RIDER_CODE` | `VARCHAR2(50)` | Yes | — | Source `user_id` kept as text; trimmed and uppercased in `06_clean.sql` before it is matched to `RIDERS.RIDER_CODE`. |
| `OPERATING_DATE` | `VARCHAR2(30)` | Yes | — | Raw `YYYY-MM-DD` text; type conversion happens with `TO_DATE` in `07_load_tables.sql`, so a bad date cannot reject the import. |
| `DISTANCE_KM` | `VARCHAR2(50)` | Yes | — | Raw distance text; validated by regular expression in `06_clean.sql` and converted with `TO_NUMBER` on load. |
| `DURATION_MIN` | `VARCHAR2(50)` | Yes | — | Raw duration text; converted with `TO_NUMBER` on load. |
| `IDLE_TIME_MIN` | `VARCHAR2(50)` | Yes | — | Raw idle-time text; converted with `TO_NUMBER` on load. |
| `REVENUE_KES` | `VARCHAR2(50)` | Yes | — | Raw income text; converted with `TO_NUMBER` on load and left `NULL` when the source cell is blank. |
| `MAINTENANCE_KES` | `VARCHAR2(50)` | Yes | — | Raw maintenance-cost text; converted with `TO_NUMBER` on load. |
| `FUEL_COST_KES` | `VARCHAR2(50)` | Yes | — | Fuel-only source field kept as text; source blanks become `NULL` in `DAILY_OPERATIONS`. |
| `FUEL_UNIT_COST_KES_PER_L` | `VARCHAR2(50)` | Yes | — | Fuel-only unit-cost text; converted with `TO_NUMBER` for fuel groups only. |
| `FUEL_AMOUNT_L` | `VARCHAR2(50)` | Yes | — | Fuel-only consumed-litres text; converted with `TO_NUMBER` for fuel groups only. |
| `BATTERY_SWAP_COST_KES` | `VARCHAR2(50)` | Yes | — | Electric-only source field kept as text; converted with `TO_NUMBER` for the electric group only. |
| `KWH_CHARGING` | `VARCHAR2(50)` | Yes | — | Electric-only charging text; converted with `TO_NUMBER` for the electric group only. |

| Staging table | Columns after rider/date mapping |
|---|---|
| `STG_DAILY_BASELINE_FUEL` | `RIDER_CODE`, `OPERATING_DATE`, `DISTANCE_KM`, `DURATION_MIN`, `IDLE_TIME_MIN`, `REVENUE_KES`, `MAINTENANCE_KES`, `FUEL_COST_KES`, `FUEL_UNIT_COST_KES_PER_L`, `FUEL_AMOUNT_L` |
| `STG_DAILY_TRANSITION_FUEL` | `RIDER_CODE`, `OPERATING_DATE`, `DISTANCE_KM`, `DURATION_MIN`, `IDLE_TIME_MIN`, `REVENUE_KES`, `MAINTENANCE_KES`, `FUEL_COST_KES`, `FUEL_UNIT_COST_KES_PER_L`, `FUEL_AMOUNT_L` |
| `STG_DAILY_TRANSITION_ELECTRIC` | `RIDER_CODE`, `OPERATING_DATE`, `DISTANCE_KM`, `DURATION_MIN`, `IDLE_TIME_MIN`, `REVENUE_KES`, `MAINTENANCE_KES`, `BATTERY_SWAP_COST_KES`, `KWH_CHARGING` |

## 3. Constraint naming convention

| Type | Prefix | Example |
|---|---|---|
| Primary key | `pk_<table>` | `pk_daily_operations` |
| Foreign key | `fk_<child>_<parent>` | `fk_daily_riders` |
| Unique | `uq_<table>_<column>` | `uq_riders_code` |
| Check | `ck_<table>_<column>` | `ck_daily_revenue` |
| Not null | `nn_<table>_<column>` | `nn_daily_revenue` |
| Index | `idx_<table>_<column>` | `idx_daily_source_group` |
| View | `vw_<purpose>` | `vw_daily_totals` |

All business constraints are named; the output of `08_constraint_tests.sql` and `10_validation.sql` must show `ENABLED` and `VALIDATED`. Oracle stores `NOT NULL` rules as check constraints (`constraint_type = 'C'`), so the extra `nn_` prefix is used only to distinguish mandatory-column rules from value-check rules.

## 4. Referential actions

### 4.1 Rule table (assignment format)

| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
|---|---|---|---|
| `ON DELETE CASCADE` | Supported | When a parent row is deleted, Oracle automatically deletes all matching child rows in the same statement/transaction. | Use when child rows have no meaning without the parent. In MotoTrack, `MAINTENANCE_EVENTS` is removed with its rider because an event detail cannot exist without the rider. |
| `ON DELETE SET NULL` | Supported (FK column must be nullable) | When a parent row is deleted, Oracle sets the child FK column to `NULL` but keeps the child row. | Use when the child record should survive but its optional parent reference is no longer valid. In MotoTrack, deleting a maintenance type clears `MAINTENANCE_EVENTS.MAINTENANCE_TYPE` so event history remains. |
| `NO ACTION` / `RESTRICT` | `NO ACTION` is Oracle's default (no clause written). The `RESTRICT` keyword is not supported in Oracle; it exists in MySQL and PostgreSQL. | Oracle prevents deletion/update of the parent row if matching child rows exist; the delete is rejected with an integrity error. | Use when child history must be preserved and parent removal would break business meaning. In MotoTrack, riders/groups with `DAILY_OPERATIONS` cannot be deleted because financial history must never be lost. |
| `ON UPDATE CASCADE` | Not supported in Oracle (available in MySQL, PostgreSQL, SQL Server) | Oracle does not cascade parent key updates to child rows. Updating a referenced key requires manual handling and will fail if child rows still reference the old value. | Avoid updating primary/business keys. Use stable surrogate identity keys; if a business code must change, update parent and child rows explicitly in one controlled transaction. |

### 4.2 Project foreign-key decision table

| Foreign key name | Child table / column | Parent table / column | Rule chosen | Why this rule |
|---|---|---|---|---|
| `FK_DAILY_RIDERS` | `DAILY_OPERATIONS.RIDER_ID` | `RIDERS.RIDER_ID` | `NO ACTION` (Oracle default) | Daily financial history must never lose its rider; delete is rejected while daily rows exist. |
| `FK_DAILY_SOURCE_GROUP` | `DAILY_OPERATIONS.SOURCE_GROUP` | `SOURCE_GROUP.GROUP_CODE` | `NO ACTION` (Oracle default) | Group codes describe historical study phase and must not be deleted from loaded facts. |
| `FK_MAINTENANCE_RIDERS` | `MAINTENANCE_EVENTS.RIDER_ID` | `RIDERS.RIDER_ID` | `ON DELETE CASCADE` | An event detail cannot exist without its rider, so removing a rider removes optional events. |
| `FK_MAINTENANCE_EVENT_TYPE` | `MAINTENANCE_EVENTS.MAINTENANCE_TYPE` | `MAINTENANCE_TYPE.TYPE_CODE` | `ON DELETE SET NULL` | An event may survive the removal of a category; the optional category is cleared instead of deleting the event. |

Oracle supports `ON DELETE CASCADE` and `ON DELETE SET NULL`. `NO ACTION` is the default when no `ON DELETE` clause is written. Oracle does not support a `RESTRICT` keyword and does not support `ON UPDATE CASCADE`.

## 5. Indexes

| Index | Column(s) | Justification |
|---|---|---|
| `PK_*` constraint indexes | Primary keys | Oracle enforces uniqueness and is stored in `MOTOTRACK_IDX` |
| `UQ_*` constraint indexes | Unique business keys | Enforces unique rider codes, group names, daily keys and type names |
| `IDX_DAILY_OPERATIONS_RIDER_ID` | `DAILY_OPERATIONS(RIDER_ID)` | Indexes the rider FK used by rider joins |
| `IDX_DAILY_SOURCE_GROUP` | `DAILY_OPERATIONS(SOURCE_GROUP)` | Indexes the group FK used by every group comparison |
| `IDX_MAINT_EVENTS_RIDER_ID` | `MAINTENANCE_EVENTS(RIDER_ID)` | Indexes the rider FK used when listing events for one rider |
| `IDX_MAINT_EVENTS_TYPE` | `MAINTENANCE_EVENTS(MAINTENANCE_TYPE)` | Indexes the FK used by the `ON DELETE SET NULL` lookup |
| `IDX_DAILY_GROUP_DATE_ACTIVITY` | `DAILY_OPERATIONS(SOURCE_GROUP, OPERATING_DATE, RIDER_ID)` | Composite index for group-and-date range reports; its leading column also covers the group FK |
| `IDX_RIDERS_CODE_UPPER` | `RIDERS(UPPER(RIDER_CODE))` | Function-based index for case-insensitive rider-code lookup |

`03_indexes.sql` drops the six project indexes before capturing the BEFORE plan, so the comparison is valid on every run. For the 88-row electric-group query, the BEFORE plan is `TABLE ACCESS FULL` (cost 11, plan hash `4155330671`) and the AFTER plan is `INDEX RANGE SCAN` on `IDX_DAILY_SOURCE_GROUP` (cost 3, plan hash `2110853513`). The results are captured in `screenshots/07_phase4/05_execution_plan_before.png` and `06_execution_plan_after.png`.

## 6. Views

| View | Type | Purpose |
|---|---|---|
| `VW_DAILY_PERFORMANCE` | Reporting join | Joins riders to daily facts and derives total cost, profit and per-kilometre measures |
| `VW_RIDER_SUMMARY` | `GROUP BY` summary | Totals active days and profit per rider and group |
| `VW_DAILY_TOTALS` | `GROUP BY` summary, `WITH READ ONLY` | Safe daily group totals; read-only prevents report users from changing source facts |
| `VW_MAINTENANCE_SUMMARY` | `GROUP BY` summary, `WITH READ ONLY` | Summarises optional maintenance events per rider |

Each view is queried in `04_views.sql`, and the results are captured as Phase IV evidence.

## 7. Key updates in Oracle

1. Oracle has no `ON UPDATE CASCADE`, so no parent-key change is ever propagated automatically.
2. Surrogate identity keys (`RIDER_ID`, `DAILY_ID`, `MAINTENANCE_EVENT_ID`, `AUDIT_ID`) are never updated; only their non-key attributes change.
3. Business codes (`RIDER_CODE`, `GROUP_CODE`, `TYPE_CODE`) are stable, but if one must change, update the parent and then the child foreign keys explicitly inside one transaction.
4. If any child update fails, roll back the whole transaction; `NO ACTION` also blocks parent deletion while historical child rows exist.

## 8. Cleaning and load rules

| Step | Script | Rule |
|---|---|---|
| Import | `05_staging_load.sql` | SQL*Loader skips the CSV header and loads every field as text |
| Trim | `06_clean.sql` | `TRIM` all staging columns and report the number of rows changed |
| Case variants | `06_clean.sql` | Apply `UPPER` to rider codes and report how many values changed |
| Blanks | `06_clean.sql` | Convert blank text to `NULL`; never substitute zero |
| Key fields | `06_clean.sql` | Remove rows with no rider code or date |
| Duplicates | `06_clean.sql` | Remove exact duplicate rows with `ROW_NUMBER()` and report the count |
| Format checks | `06_clean.sql` | Count invalid `YYYY-MM-DD` dates and non-numeric measures |
| Parent load | `07_load_tables.sql` | Merge `SOURCE_GROUP`, `MAINTENANCE_TYPE`, then `RIDERS` before daily facts |
| Fact load | `07_load_tables.sql` | Assign the group from the staging table and upsert on `(RIDER_ID, SOURCE_GROUP, OPERATING_DATE)` |
| Re-run | `07_load_tables.sql` | Matching daily rows are updated, not duplicated |

The profiled source files are already clean, so `06_clean.sql` is expected to report zero for every remediation count; zero is a valid recorded result and proves the rules ran without finding defects. No synthetic defects are added to the raw files.

## 9. Expected validation results

| Check | Expected |
|---|---:|
| Baseline staging rows | 1,480 |
| Transition-control staging rows | 1,150 |
| Transition-electric staging rows | 88 |
| `RIDERS` rows | 119 |
| `SOURCE_GROUP` rows | 3 |
| `MAINTENANCE_TYPE` rows | 5 |
| `DAILY_OPERATIONS` rows | 2,718 |
| Orphans, duplicate daily keys, invalid fuel/electric splits | 0 |
| Constraints | `ENABLED` and `VALIDATED` |

## 10. Scope and assumptions

1. The fact grain is one rider/group/day; individual trips are not loaded.
2. The source files do not contain `trip_count`; no count is inferred.
3. Missing financial values remain `NULL`; profit is calculated only on financially complete days.
4. Rider-to-group is a dated many-to-many relationship: one rider appears in several groups and one group contains many riders. It is resolved by the junction-style fact table `DAILY_OPERATIONS` through `(RIDER_ID, SOURCE_GROUP, OPERATING_DATE)`; no separate trip-level M:N table exists.
5. Daily maintenance is an aggregate and is never copied into `MAINTENANCE_EVENTS`.
6. `AUDIT_LOG` is used by the optional original `03_sql/` audit trigger and has no foreign key by design.
