# MotoTrack Phase VI Advanced Programming and Auditing Report

**Name:** Irakiza Blaise  
**Student ID:** 29289  
**Group:** I  
**Project:** MotoTrack

## Deliverable Status

Phase VI implements restricted weekday/holiday writes, allowed and denied audit
entries, simple triggers, a compound trigger, least-privilege roles and safe
bind-variable lookups.

## 1. Holidays

`FN_MOTOTRACK_IS_RESTRICTED(p_test_date)` returns `Y` for Monday through Friday
and for every date found in `MOTOTRACK_HOLIDAYS`. The function compares
`TRUNC(holiday_date)` with `TRUNC(p_test_date)`. The setup script seeds the first
day of the upcoming month as an example. Administrators maintain real public
holidays for the upcoming month. At month or year boundaries, `ADD_MONTHS`
and `TRUNC(...,'MM')` calculate the new calendar month without assuming fixed
month lengths; `TRUNC` normalizes the date before exact comparison.

## 2. Triggers

Simple triggers protect `RIDERS` and `MAINTENANCE_EVENTS`. The compound trigger
protects `DAILY_OPERATIONS` and evaluates every row of a multi-row statement.
This is useful because a compound trigger gives one consistent implementation
for statement-level setup and row-level decisions. Separate simple triggers
cannot express the same shared, statement-aware control in a single unit.

## 3. Auditing denied changes

`PRC_LOG_MOTOTRACK_SECURITY_ATTEMPT` uses `PRAGMA AUTONOMOUS_TRANSACTION`.
The trigger records the attempt and commits that audit row, then raises
`ORA-20261`, `ORA-20262`, or `ORA-20263`. The parent DML is rolled back, while
the autonomous audit transaction remains saved. Therefore denied writes do not
change MotoTrack data but still appear as `DENIED`.

## 4. Performance tracing

The TKPROF reports are `trace/phase6_allowed.prf` and
`trace/phase6_filtered.prf`. Their non-recursive totals are:

| Report | Parse calls | Execute calls | Fetch calls | CPU time | Elapsed time | Consistent reads |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Allowed | 3 | 3 | 11 | 0.01 s | 0.00 s | 55 |
| Filtered | 2 | 2 | 11 | 0.01 s | 0.02 s | 39 |

The allowed report includes two SELECT statements and an `ALTER SESSION`
statement used to stop tracing. Its grouped query fetched 117 result rows after
a full scan of 2,239 `DAILY_OPERATIONS` rows (37 consistent reads). The count
query used a fast full scan of the primary-key index (18 consistent reads).
The filtered report contains two SELECT statements: its source-group query
used `IDX_DAILY_SOURCE_GROUP`, accessed 1,150 matching rows, and returned 108
grouped rows (22 consistent reads); its date-count query used an index full
scan (17 consistent reads).

Both reports show 11 fetch calls overall. The filtered report has fewer
consistent reads, but these are different queries and therefore not a
controlled before-and-after comparison. The filtered report also has a library
cache parse miss and reports 0.02 seconds elapsed, while the allowed report's
0.00 seconds is rounded; these small timings do not establish that one
transaction is faster. The date predicate includes a broad range, so the index
full scan is not evidence that an index is always preferable.

Based on these results, retain the source-group index as a candidate for
selective source-group lookups, but do not force indexes solely with hints.
For a reliable performance decision, trace the same representative queries
with and without the hints under comparable data and cache conditions, then
compare elapsed time, consistent reads, and execution plans. The recorded
reports are the evidence for this preliminary comparison.

## 5. Access control

The `MOTOTRACK_OPERATOR` role has DML on protected business tables and may
execute the restriction function. The `MOTOTRACK_AUDITOR` role is limited to
read-only audit and holiday objects. Grants are role based rather than copied
between individual user accounts. Oracle privileges block users who have not
been granted role membership or direct object privileges.

## 6. SQL injection

Dynamic SQL is not used for the rider lookup. `FN_IS_RIDER_CODE_VALID`
compares a bind parameter to table values. Test input such as
`RIDER' OR '1'='1` must return `N`. The security code also uses bind parameters
in procedure calls and static SQL. Value concatenation is used only to build
human-readable error text, never executable SQL.

## 7. Testing date-dependent behavior

The test script calls `FN_MOTOTRACK_IS_RESTRICTED` with explicit dates and
temporarily inserts `SYSDATE` into `MOTOTRACK_HOLIDAYS`. It rolls back test
data while leaving autonomous audit rows committed. On a normal weekday the
weekday test is denied; on weekends a row should be allowed; when today is
temporarily marked as a holiday it is denied.

## 8. Feedback

The autonomous audit pattern cleanly separates audit persistence from the
rolled-back business transaction. The most difficult area is maintaining
dependable test behavior while Oracle session date and locale are different.
Future work should add a DBA-maintained upcoming-holiday load procedure,
generate real TKPROF files on the database host, and add a formal role
approval matrix.

## Evidence screenshots

The test-results capture shows the PDB and the weekday, weekend, holiday, and
SQL-injection checks. The audit capture shows the PDB, user, operation, and
allowed or denied outcome. The privilege-test capture shows the PDB, blocked
user, and expected `ORA-00942` denial.

![Phase VI test results](../screenshots/Screenshot%202026-12-05%20205012.png)

![Phase VI audit log](../screenshots/Screenshot%202026-12-05%20205100.png)

![Phase VI blocked-user privilege test](../screenshots/Screenshot%202026-12-05%20205955.png)
