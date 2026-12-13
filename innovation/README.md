# MotoTrack Power BI Innovation

**Student:** Irakiza Blaise
**Student ID:** 29289
**Group:** I
**Project:** MotoTrack
**PDB:** `I_29289_BLAISE_MOTOTRACK_DB`

## Purpose

Power BI is the MotoTrack innovation: an interactive analytics layer over the
Oracle reporting views. It reads live data from the PDB and shows:

- Daily revenue, total cost and profit.
- Profit margin, completeness and average daily profit.
- Revenue, cost and profit per kilometre.
- Rider and source-group performance and rankings.
- Fuel versus electric operating trends.
- Maintenance totals and, optionally, the Phase VI security audit.

Power BI is read-only. It does not bypass Oracle security or business rules.

## Files in this folder

| File | Purpose |
|---|---|
| `POWERBI_GUIDE.md` | Full step-by-step build and live-demo guide |
| `mototrack_measures.dax` | Copy-paste DAX measures for every visual |
| `MototrackOracleViews.pq` | Power Query source template (Oracle connector) |
| `sql/00_powerbi_objects.sql` | Dimension views, security view and read-only grants |
| `screenshots/` | Evidence captured during the build and demo |

## Step 1 - Prepare Oracle

Connect as `BLAISE_ADMIN` to `I_29289_BLAISE_MOTOTRACK_DB` and run:

```sql
@innovation/sql/00_powerbi_objects.sql
```

This creates the dimension and audit views and grants `SELECT` to
`MOTOTRACK_REPORT` if that reporting user already exists. It does not create the
user and does not store any password.

Verify:

```sql
SELECT COUNT(*) AS daily_rows FROM vw_daily_performance;  -- expect 2718
SELECT COUNT(*) AS riders     FROM vw_pbi_rider_dim;      -- expect 119
SELECT COUNT(*) AS groups     FROM vw_pbi_group_dim;      -- expect 3
```

Expected KPI totals: revenue 4,648,120 KES, cost 1,572,900 KES, profit
3,026,010 KES, 2,195 complete days across 2,718 active days and 119 riders.
The full group and audit breakdown is in `POWERBI_GUIDE.md` section 9.

## Step 2 - Connect Power BI Desktop

1. Install the 64-bit Oracle Client for Microsoft Tools and restart Power BI.
2. **Get data > More... > Database > Oracle database**.
3. Server: the TNS alias `I_29289_BLAISE_MOTOTRACK_DB`, or
   `//<host>:1521/I_29289_BLAISE_MOTOTRACK_DB`.
4. Data Connectivity mode: **Import**.
5. Credentials: the read-only reporting user and `<your_password>`. Never save
   the password in a file or commit it.
6. Import `VW_DAILY_PERFORMANCE`, `VW_PBI_RIDER_DIM`, `VW_PBI_GROUP_DIM`,
   `VW_MAINTENANCE_SUMMARY` and `VW_PBI_SECURITY_AUDIT`.
7. Do not relate `VW_DAILY_TOTALS` to the daily fact; it is already aggregated.

If the Oracle connector is unavailable, use `MototrackOracleViews.pq` from
**Transform data > New source > Blank query > Advanced Editor**.

## Step 3 - Build the model

- Create the `DimDate` table from `POWERBI_GUIDE.md` and mark it as a date table.
- Relate `DimDate[Date]` to `VW_DAILY_PERFORMANCE[OPERATING_DATE]`.
- Relate `VW_PBI_RIDER_DIM[RIDER_CODE]` and
  `VW_PBI_GROUP_DIM[GROUP_CODE]` to the matching fact columns.
- Keep all cross-filter directions single.
- Add the measures from `mototrack_measures.dax`.

## Suggested dashboard pages

1. **Fleet Overview** - KPIs, revenue/cost/profit line, group profit column,
   completeness donut and date/group slicers.
2. **Rider Performance** - rider table, top-10 profit bar and efficiency scatter.
3. **Efficiency and Trends** - profit/cost per km over time, weekday averages
   and a group-by-month matrix.
4. **Maintenance (optional)** - event counts and maintenance totals per rider.
5. **Security Audit (optional)** - denied versus allowed attempts, denied by
   user and the audit detail table.

## Security

Power BI connects with the read-only `MOTOTRACK_REPORT` account, which has
`SELECT` only on the reporting views. The views are `WITH READ ONLY`, and all
business writes remain blocked by the Phase VI triggers even when the dashboard
is refreshed. A denied weekday or holiday write is still saved in
`MOTOTRACK_SECURITY_AUDIT` and can be displayed on the optional audit page.

No password or connection secret belongs in this repository.

## Evidence to capture

Place screenshots in `screenshots/` showing:

- Power BI connected to the PDB (connection dialog with the PDB name).
- The model view with the relationships.
- Fleet, rider and efficiency pages with filters applied.
- A denied action and the matching audit row (page 5).
- Oracle SQL Developer showing the PDB name and matching row counts.

## Screenshot evidence currently available

- `screenshots/03_fleet_overview.png` shows the Power BI visual layout.
- `screenshots/05_efficiency_trends.png` shows the profit, revenue and
  revenue-per-kilometre comparison.

Additional screenshots should be added for the Oracle connection, model
relationships, rider performance, security audit and PDB row counts before the
live defence.
