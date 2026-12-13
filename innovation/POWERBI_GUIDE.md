# MotoTrack Power BI Dashboard - Build Guide

**Student:** Irakiza Blaise
**Student ID:** 29289
**Group:** I
**Project:** MotoTrack
**PDB:** `I_29289_BLAISE_MOTOTRACK_DB`
**Course:** INSY 8311 - Database Development with PL/SQL

This guide builds a live, interactive Power BI dashboard on the MotoTrack
Oracle views. Power BI is the innovation; PL/SQL stays the source of truth for
business rules and triggers.

---

## 1. What you will build

| Page | Purpose | Main visuals |
|---|---|---|
| 1. Fleet Overview | Executive KPIs and trend | KPI cards, revenue/cost/profit line, group column chart, slicers |
| 2. Rider Performance | Compare riders | Detail table, top-10 bar, revenue-vs-profit scatter |
| 3. Efficiency and Trends | Per-km and day-of-week analysis | Line chart, weekday column chart, group matrix |
| 4. Maintenance (optional) | Maintenance events per rider | Table and bar chart |
| 5. Security Audit (optional) | Denied/allowed write attempts | KPI cards, denied-by-user chart, audit detail table |

### Quick start (about 30 minutes)

1. Run `@innovation/sql/00_powerbi_objects.sql` as `BLAISE_ADMIN`.
2. Open Power BI Desktop > **Get data > Oracle database**.
3. Server: `I_29289_BLAISE_MOTOTRACK_DB` (or `//host:1521/I_29289_BLAISE_MOTOTRACK_DB`).
4. Import `VW_DAILY_PERFORMANCE`, `VW_PBI_RIDER_DIM`, `VW_PBI_GROUP_DIM`.
5. Create `DimDate` from section 5 and mark it as a date table.
6. Create the three relationships from section 6.
7. Add the measures from `mototrack_measures.dax`.
8. Build page 1 from section 8 (cards, line chart, group column, slicers).
9. Compare the cards with the expected values in section 9.
10. Save the `.pbix` and take the screenshots listed in section 11.

---


## 2. Prerequisites

1. Oracle Database running with the PDB `I_29289_BLAISE_MOTOTRACK_DB` open.
2. Phases III, IV, V and VI already executed so these objects exist:
   - `VW_DAILY_PERFORMANCE`
   - `VW_RIDER_SUMMARY`
   - `VW_DAILY_TOTALS`
   - `VW_MAINTENANCE_SUMMARY`
   - `MOTOTRACK_SECURITY_AUDIT` (needed only for the optional audit page)
3. 64-bit **Oracle Client for Microsoft Tools** (or the Oracle provider that
   matches your Power BI Desktop build). Install it, then restart Power BI.
4. Power BI Desktop (64-bit).
5. The support script in this folder executed once:
   `innovation/sql/00_powerbi_objects.sql` (creates dimension views and the
   security view).

### Run the support script

In SQL Developer or SQL*Plus, connected as `BLAISE_ADMIN`:

```sql
@innovation/sql/00_powerbi_objects.sql
```

The script is re-runnable. It creates:

| Object | Used for |
|---|---|
| `VW_PBI_RIDER_DIM` | Rider dimension (one row per rider) |
| `VW_PBI_GROUP_DIM` | Source-group dimension with a friendly `GROUP_LABEL` |
| `VW_PBI_SECURITY_AUDIT` | Phase VI audit rows for the optional audit page |

It also grants read-only access to `MOTOTRACK_REPORT` **if that user already
exists**. Creating the user itself needs a DBA; see section 10.

### Verify before opening Power BI

```sql
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

SELECT COUNT(*) AS daily_rows FROM vw_daily_performance;        -- expect 2718
SELECT COUNT(*) AS rider_rows FROM vw_pbi_rider_dim;            -- expect 119
SELECT COUNT(*) AS group_rows FROM vw_pbi_group_dim;            -- expect 3
```

If `daily_rows` is not 2718, stop and fix the Phase IV load first.

---

## 3. Connect Power BI Desktop to the PDB

1. Open Power BI Desktop.
2. **Home > Get data > More... > Database > Oracle database > Connect**.
3. In **Server**, enter one of:
   - The TNS alias: `I_29289_BLAISE_MOTOTRACK_DB`
   - Or host/port/service: `//localhost:1521/I_29289_BLAISE_MOTOTRACK_DB`
     (replace `localhost` with the database host)
4. Leave **Data Connectivity mode** as **Import** for the live demo. DirectQuery
   also works but needs a gateway after publishing.
5. When prompted, choose **Database** credentials and enter the read-only
   reporting user (or `BLAISE_ADMIN` only for local practice). Use the
   placeholder password `<your_password>`; never save it in a file or commit it.
6. In the **Navigator**, open the `BLAISE_ADMIN` schema and tick:
   - `VW_DAILY_PERFORMANCE` (the fact table)
   - `VW_PBI_RIDER_DIM`
   - `VW_PBI_GROUP_DIM`
   - `VW_MAINTENANCE_SUMMARY` (optional page)
   - `VW_PBI_SECURITY_AUDIT` (optional page)
7. Do **not** load `VW_DAILY_TOTALS` into the same model. It is already
   aggregated, so relating it to the daily fact would double-count. Use it only
   to validate totals in SQL.
8. Click **Transform Data**.

### Fallback: Oracle provider is not listed

Use the Power Query template in `MototrackOracleViews.pq`:

1. Home > Transform data > New source > Blank query.
2. Open **Advanced Editor** and paste the template.
3. Replace `<PDB_SERVICE_NAME>` and `<SCHEMA>` (usually `BLAISE_ADMIN`).
4. Rename the query `VW_DAILY_PERFORMANCE`, then duplicate it and change
   `ViewName` for each other view.

---

## 4. Clean the data in Power Query

For every imported query:

1. Set `OPERATING_DATE` (and `LAST_EVENT_DATE` / `ATTEMPT_DATE`) to **Date**,
   not Date/Time.
2. Keep numeric measures as **Decimal Number**.
3. Keep `RIDER_CODE`, `SOURCE_GROUP`, `GROUP_CODE` and `GROUP_LABEL` as **Text**.
4. Trim text columns: right-click the column > Transform > Trim.
5. Do not replace blank profit or cost values with `0`. A blank `PROFIT_KES`
   means the day is not financially complete; this is a business rule.
6. Click **Close & Apply**.

Then, in the **Data** view, confirm the column data types and rename the tables
if you want friendly names. If you rename tables or columns, update the DAX in
section 7 to match. The simplest path is to keep the imported names exactly as
shown here so the measures can be pasted unchanged.

---

## 5. Create the date dimension

**Modeling > New table** and paste:

```dax
DimDate =
ADDCOLUMNS (
    CALENDAR ( DATE ( 2023, 11, 1 ), DATE ( 2023, 12, 31 ) ),
    "Year", YEAR ( [Date] ),
    "Month Number", MONTH ( [Date] ),
    "Month", FORMAT ( [Date], "mmm" ),
    "Month Year", FORMAT ( [Date], "mmm yyyy" ),
    "Day Name", FORMAT ( [Date], "ddd" ),
    "Day Number", WEEKDAY ( [Date], 2 ),
    "Is Weekend", WEEKDAY ( [Date], 2 ) >= 6
)
```

Then:

1. Select `DimDate[Date]` and set **Format** to `dd mmm yyyy`.
2. Select `DimDate` > **Table tools > Mark as date table** > `Date`.
3. In the **Data** view, select `Month` and use **Sort by column > Month Number**.
4. Select `Day Name` and use **Sort by column > Day Number**.

`DimDate` covers the dataset window (13 Nov 2023 to 21 Dec 2023) with margin.

---

## 6. Build the relationships (Model view)

Create these single-direction, many-to-one relationships by dragging the
dimension column onto the fact column:

| From (dimension) | To (fact) | Cardinality |
|---|---|---|
| `DimDate[Date]` | `VW_DAILY_PERFORMANCE[OPERATING_DATE]` | One to many |
| `VW_PBI_RIDER_DIM[RIDER_CODE]` | `VW_DAILY_PERFORMANCE[RIDER_CODE]` | One to many |
| `VW_PBI_GROUP_DIM[GROUP_CODE]` | `VW_DAILY_PERFORMANCE[SOURCE_GROUP]` | One to many |
| `DimDate[Date]` | `VW_PBI_SECURITY_AUDIT[ATTEMPT_DATE]` | One to many (optional) |

Rules:

- Set cross-filter direction to **Single** on all relationships.
- Do **not** relate `VW_MAINTENANCE_SUMMARY` or `VW_PBI_SECURITY_AUDIT` to the
  daily fact table. They are separate pages.
- Hide technical keys from the report view: `DAILY_ID`, `RIDER_ID`,
  `GROUP_CODE`, `SOURCE_GROUP`, `ATTEMPT_DATE`, `DimDate[Month Number]`,
  `DimDate[Day Number]`.
- Keep `RIDER_CODE`, `GROUP_LABEL`, `OPERATING_DATE` visible.

---

## 7. Add the measures

**Modeling > New measure** for each item below, or paste them from
[`mototrack_measures.dax`](mototrack_measures.dax). Use **Home > Enter data** is
not needed; measures live in the model.

### Fleet KPIs

```dax
Total Revenue = SUM ( VW_DAILY_PERFORMANCE[REVENUE_KES] )

Total Cost = SUM ( VW_DAILY_PERFORMANCE[TOTAL_COST_KES] )

Total Profit = SUM ( VW_DAILY_PERFORMANCE[PROFIT_KES] )

Active Days = COUNTROWS ( VW_DAILY_PERFORMANCE )

Complete Days =
COUNTROWS (
    FILTER (
        VW_DAILY_PERFORMANCE,
        NOT ISBLANK ( VW_DAILY_PERFORMANCE[PROFIT_KES] )
    )
)

Data Completeness % = DIVIDE ( [Complete Days], [Active Days] )

Profit Margin % = DIVIDE ( [Total Profit], [Total Revenue] )

Average Daily Profit = DIVIDE ( [Total Profit], [Complete Days] )

Active Riders = DISTINCTCOUNT ( VW_DAILY_PERFORMANCE[RIDER_CODE] )
```

### Per-kilometre measures

```dax
Total Distance (km) = SUM ( VW_DAILY_PERFORMANCE[DISTANCE_KM] )

Revenue per Km = DIVIDE ( [Total Revenue], [Total Distance (km)] )

Cost per Km = DIVIDE ( [Total Cost], [Total Distance (km)] )

Complete Distance (km) =
CALCULATE (
    SUM ( VW_DAILY_PERFORMANCE[DISTANCE_KM] ),
    NOT ISBLANK ( VW_DAILY_PERFORMANCE[PROFIT_KES] )
)

Profit per Km = DIVIDE ( [Total Profit], [Complete Distance (km)] )
```

### Rider ranking and comparison

```dax
Rider Profit Rank =
IF (
    HASONEVALUE ( VW_PBI_RIDER_DIM[RIDER_CODE] ),
    RANKX (
        ALLSELECTED ( VW_PBI_RIDER_DIM[RIDER_CODE] ),
        [Total Profit],
        ,
        DESC,
        DENSE
    )
)

Profit Share of Selected Groups =
DIVIDE ( [Total Profit], CALCULATE ( [Total Profit], ALLSELECTED ( VW_PBI_GROUP_DIM ) ) )
```

### Weekday analysis

```dax
Weekend Profit = CALCULATE ( [Total Profit], DimDate[Is Weekend] = TRUE )

Weekday Profit = CALCULATE ( [Total Profit], DimDate[Is Weekend] = FALSE )
```

### Security audit (optional page)

```dax
Audit Attempts = COUNTROWS ( VW_PBI_SECURITY_AUDIT )

Denied Attempts =
CALCULATE ( [Audit Attempts], VW_PBI_SECURITY_AUDIT[RESULT] = "DENIED" )

Allowed Attempts =
CALCULATE ( [Audit Attempts], VW_PBI_SECURITY_AUDIT[RESULT] = "ALLOWED" )

Denied % = DIVIDE ( [Denied Attempts], [Audit Attempts] )
```

Format the currency measures as `"KSh " #,##0` (or `#,##0.00`) and the
percentage measures as `0.0%`.

---

## 8. Build the report pages

Use the theme colours below so fuel, electric and profit read consistently:
fuel `#E67E22`, electric `#27AE60`, baseline `#2C3E50`, cost `#E74C3C`,
profit `#1ABC9C`.

### Page 1 - Fleet Overview

1. Add a title text box: `MotoTrack - Motorcycle Taxi Profit Dashboard`.
2. **Card** visuals (Format > Callout value):
   - `Total Revenue`, `Total Cost`, `Total Profit`, `Profit Margin %`,
     `Complete Days`, `Active Riders`.
3. **Line chart**:
   - X-axis: `DimDate[Date]`
   - Y-axis: `Total Revenue`, `Total Cost`, `Total Profit`
   - Legend on, title `Daily revenue, cost and profit (KES)`.
4. **Clustered column chart**:
   - X-axis: `VW_PBI_GROUP_DIM[GROUP_LABEL]`
   - Y-axis: `Total Profit`, `Profit per Km`
   - Title `Profit and efficiency by study group`.
5. **Donut chart**:
   - Legend: `VW_PBI_GROUP_DIM[GROUP_LABEL]`
   - Values: `Complete Days`
   - Title `Complete days by group`.
6. **Slicers** (top of page):
   - `DimDate[Date]` as a **Between** slicer.
   - `VW_PBI_GROUP_DIM[GROUP_LABEL]` as a **Tile** or **Dropdown** slicer.
7. Add a note: `Source: Oracle PDB I_29289_BLAISE_MOTOTRACK_DB - import refresh`.

### Page 2 - Rider Performance

1. **Table**:
   - `VW_PBI_RIDER_DIM[RIDER_CODE]`
   - `VW_PBI_GROUP_DIM[GROUP_LABEL]`
   - `Active Days`
   - `Complete Days`
   - `Total Profit`
   - `Profit per Km`
   - `Rider Profit Rank`
   - Sort by `Total Profit` descending.
2. **Bar chart (top 10)**:
   - Y-axis: `VW_PBI_RIDER_DIM[RIDER_CODE]`
   - X-axis: `Total Profit`
   - Filters pane > `RIDER_CODE` > **Top N** = 10 by `Total Profit`.
3. **Scatter chart**:
   - X-axis: `Revenue per Km`
   - Y-axis: `Profit per Km`
   - Details: `VW_PBI_RIDER_DIM[RIDER_CODE]`
   - Size: `Complete Days`
   - Legend: `VW_PBI_GROUP_DIM[GROUP_LABEL]`
   - Title `Revenue versus profit efficiency per rider`.
4. Add a **Drill through** field well on this page: `RIDER_CODE`, so page 1
   can drill from a group to its riders.

### Page 3 - Efficiency and Trends

1. **Line chart**:
   - X-axis: `DimDate[Date]`
   - Y-axis: `Profit per Km`, `Cost per Km`
   - Title `Daily efficiency per kilometre`.
2. **Column chart**:
   - X-axis: `DimDate[Day Name]`
   - Y-axis: `Average Daily Profit`
   - Title `Average daily profit by day of week`.
3. **Matrix**:
   - Rows: `VW_PBI_GROUP_DIM[GROUP_LABEL]`
   - Columns: `DimDate[Month Year]`
   - Values: `Total Profit`, `Complete Days`
   - Turn on conditional formatting for `Total Profit`.
4. **Card**: `Data Completeness %` with a note that incomplete days are
   expected and are not counted as zero profit.

### Page 4 - Maintenance (optional)

1. Import `VW_MAINTENANCE_SUMMARY` as a standalone table (no relationship).
2. **Table**: `RIDER_CODE`, `EVENTS`, `TOTAL_MAINTENANCE_KES`,
   `LAST_EVENT_DATE`.
3. **Bar chart**: top 10 riders by `TOTAL_MAINTENANCE_KES`.
4. Add a note: `Maintenance events are optional; riders with no events show 0`.

### Page 5 - Security Audit (optional)

Run the Phase VI tests first, otherwise the view is empty.

1. **Cards**: `Denied Attempts`, `Allowed Attempts`, `Denied %`,
   `Audit Attempts`.
2. **Clustered bar chart**:
   - Y-axis: `VW_PBI_SECURITY_AUDIT[ATTEMPTED_USER]`
   - X-axis: `Denied Attempts`
   - Title `Denied write attempts by user`.
3. **Column chart**:
   - X-axis: `VW_PBI_SECURITY_AUDIT[OPERATION_NAME]`
   - Y-axis: `Audit Attempts`
   - Legend: `RESULT`.
4. **Table**: `ATTEMPTED_AT`, `ATTEMPTED_USER`, `TABLE_NAME`, `OPERATION_NAME`,
   `RESULT`, `DETAILS`.
5. Add a text box: `Business rules remain in Oracle PL/SQL; Power BI is read-only`.

---

## 9. Validate the dashboard against Oracle

Run these in SQL Developer and compare to the page 1 cards:

```sql
SELECT ROUND(SUM(revenue_kes), 2)              AS total_revenue,
       ROUND(SUM(total_cost_kes), 2)           AS total_cost,
       ROUND(SUM(profit_kes), 2)               AS total_profit,
       COUNT(profit_kes)                       AS complete_days,
       COUNT(*)                                AS active_days
FROM vw_daily_performance;

SELECT source_group,
       COUNT(*)                                AS active_days,
       COUNT(profit_kes)                       AS complete_days,
       ROUND(SUM(profit_kes), 2)               AS profit
FROM vw_daily_performance
GROUP BY source_group
ORDER BY source_group;
```

If a number differs, check the slicer/filter state in Power BI and confirm that
the date range covers the full dataset.

### Expected values on `I_29289_BLAISE_MOTOTRACK_DB`

These totals were verified against the live PDB when this guide was written:

| KPI | Expected value |
|---|---:|
| Total revenue | 4,648,120 KES |
| Total cost | 1,572,900 KES |
| Total profit | 3,026,010 KES |
| Complete days | 2,195 |
| Active days | 2,718 |
| Active riders | 119 |

| Source group | Active days | Complete days | Profit (KES) |
|---|---:|---:|---:|
| `BASELINE_FUEL` | 1,480 | 1,214 | 1,560,356 |
| `TRANSITION_CONTROL_FUEL` | 1,150 | 941 | 1,432,318 |
| `TRANSITION_TREATMENT_ELECTRIC` | 88 | 40 | 33,336 |

The optional security view currently holds 61 Phase VI attempts (21 allowed and
40 denied). If your audit page shows different counts, run
`tests/02_phase6_security_tests.sql` again before the demo.


---

## 10. Security setup (for the defence)

The exam asks for a user without the required privileges being blocked. Use a
read-only reporting account so Power BI cannot write.

1. As a DBA in the PDB, create the reporting user (replace the password):

```sql
CREATE USER mototrack_report IDENTIFIED BY "<StrongPassword>";
GRANT CREATE SESSION TO mototrack_report;
```

2. As `BLAISE_ADMIN`, run `@innovation/sql/00_powerbi_objects.sql` again. It
   detects `MOTOTRACK_REPORT` and grants `SELECT` only on the reporting views.
3. Confirm the account cannot write:

```sql
-- Connect as MOTOTRACK_REPORT
SELECT COUNT(*) FROM blaise_admin.vw_daily_performance;          -- works
INSERT INTO blaise_admin.daily_operations (rider_id, source_group, operating_date)
VALUES (1, 'BASELINE_FUEL', DATE '2023-11-20');                  -- ORA-00942
```

Expected result: selection succeeds, insert fails with `ORA-00942: table or
view does not exist` because no table privilege was granted. This is the
"access control" evidence.

4. In Power BI, use this account for the Oracle connection. The `.pq` and
   `.pbix` files contain no password; Power BI prompts each time (or stores it in
   the Windows credential store, not in the repository).
5. Keep the Phase VI demonstration: a denied weekday/holiday write still writes
   a `DENIED` row to `MOTOTRACK_SECURITY_AUDIT`, and page 5 displays it.

Because the reporting views are the only granted objects and they are
`WITH READ ONLY`, Power BI cannot bypass the procedures, triggers or audit.

---

## 11. Publish, screenshot and demo

Before the exam:

1. Save the file as
   `GrpI_29289_Irakiza_MotoTrack_presentation.pbix` (or another clear name).
2. Capture screenshots into `innovation/screenshots/`:
   - `01_powerbi_connection.png` - Oracle connection with the PDB name.
   - `02_model_relationships.png` - model view with the star relationships.
   - `03_fleet_overview.png` - page 1 with KPIs.
   - `04_rider_performance.png` - page 2.
   - `05_efficiency_trends.png` - page 3.
   - `06_security_audit.png` - page 5 after a denied write.
   - `07_oracle_pdb_proof.png` - SQL Developer showing the PDB name and counts.
3. Optional: publish to a Power BI workspace and set a scheduled refresh through
   an on-premises data gateway. For the exam, **Import + manual Refresh** is
   enough and safer on a shared lab network.

### Live demo script (about 4 minutes)

1. Open the `.pbix` and click **Home > Refresh**; point to the Oracle source and
   the PDB name.
2. Page 1: read the KPI cards, then change the group slicer; explain that values
   update from the Oracle views.
3. Page 2: sort the rider table and show the top-10 bar and scatter.
4. Page 3: show profit per km over time and the weekday chart.
5. Switch to SQL Developer, show `SELECT SYS_CONTEXT('USERENV','CON_NAME')` and
   the row counts that match the dashboard.
6. Attempt a weekday INSERT; show the trigger error. Refresh page 5 and show the
   `DENIED` audit row. State that the rule lives in PL/SQL, not in Power BI.

---

## 12. Troubleshooting

| Symptom | Fix |
|---|---|
| Oracle connector missing | Install 64-bit Oracle Client for Microsoft Tools, restart Power BI |
| `ORA-12541` / `ORA-12514` | Wrong host, port or service name; test the same string in SQL Developer |
| `ORA-00942` on refresh | Missing grant; run the support script and check the view name/schema |
| `ORA-01031` insufficient privileges | The account lacks `CREATE SESSION` or `SELECT` on the view |
| Date relationship inactive | Convert `OPERATING_DATE` to Date in Power Query; check for time values |
| Totals look doubled | `VW_DAILY_TOTALS` was related to the fact table; remove it or keep it unlinked |
| Blank profit shows as 0 | Do not replace nulls in Power Query; blank means an incomplete day |
| Credentials prompt every refresh | Expected when "Remember my credentials" is off; never hard-code passwords |

---

## 13. Evidence checklist for Task 2 (8 marks)

- [ ] Live Power BI connected to `I_29289_BLAISE_MOTOTRACK_DB`.
- [ ] At least three report pages with KPIs, trends and filters.
- [ ] Dashboard values match Oracle `vw_daily_performance`.
- [ ] Screenshots saved in `innovation/screenshots/`.
- [ ] `innovation/README.md` explains the tool, connection and how to run it.
- [ ] Security page or explanation shows denied writes still audited.
- [ ] No password or connection secret committed.
