# MotoTrack Business Process

**Student:** Irakiza Blaise  
**Student ID:** 29289  
**Group:** I  
**Project:** MotoTrack  
**Modeling tool:** Lucidchart (approved tool)  
**Published diagram link:** https://lucid.app/lucidchart/befea37d-26d0-426a-a458-4f6783f43959/view (set to "Anyone with the link can view")

## 1. Business Process Definition

**Process name:** Daily Motorcycle Operation Recording, Validation, and Profit Reporting

**Purpose:**  
To capture each rider's daily operating results, store costs and revenue in the MotoTrack system, calculate profit, and provide management with reliable performance information.

**Objectives:**
- Record daily revenue, distance, fuel/electric cost, and maintenance cost for each rider and date.
- Prevent incomplete or invalid financial records from entering operational reports.
- Calculate daily and cumulative profit using consistent PL/SQL business rules.
- Produce summaries that support rider monitoring and fleet decisions.

**Expected outcome:**  
A validated daily operations record is stored, related maintenance events are recorded when they occur, profit is calculated, audit entries are kept for protected changes, and managers receive daily/rider/group performance reports.

**Problem it addresses:**  
Motorcycle taxi income and expenses are often kept in separate informal records, making daily profit unclear, errors hard to detect, and rider/fleet comparisons unreliable.

**Why it is important to the organization:**  
The process gives the cooperative/owner timely financial control, supports fair rider evaluation, highlights unusual costs, and protects data integrity through database rules and auditing.

## 2. Actors and Responsibilities

| Actor | Type | Responsibilities |
|---|---|---|
| Rider | External user/employee | Completes daily trips; reports daily revenue, distance, energy/fuel use, and any maintenance issue/cost to the clerk. |
| Operations Clerk / Data Entry Officer | Internal user | Creates or updates rider daily records; enters maintenance events; confirms missing values are left NULL (not zero); corrects rejected entries. |
| Fleet Manager / Cooperative Supervisor | Internal management | Reviews daily and rider summaries; investigates low-profit or unusual-cost cases; decides follow-up action (coaching, maintenance check, cost control). |
| MotoTrack System (SQL/PL/SQL) | System | Validates keys and constraints; stores riders, groups, daily operations, maintenance events; calculates profit via functions/procedures/package; blocks restricted DML by trigger; writes audit log entries. |
| Maintenance Provider / Workshop | External stakeholder | Performs repairs/services and provides maintenance cost/details used for maintenance event records. |
| Power BI Reporting Viewer | Reporting system | Reads approved Oracle reporting views and displays KPIs/trends for management; does not bypass Oracle business rules. |

## 3. Business Process Model (BPMN/UML Activity Diagram Instructions)

Draw this in Lucidchart as a BPMN process diagram (or UML Activity Diagram with swimlanes). Use these swimlanes: **Rider**, **Operations Clerk**, **MotoTrack System**, **Fleet Manager**. Show Maintenance Provider as an external pool/message source if using BPMN.

### Required flow
- **Start event (Rider):** Workday ends / daily summary ready.
- **Task (Rider):** Submit daily operation summary (date, distance, revenue, fuel/electric cost, maintenance note).
- **Task (Operations Clerk):** Receive summary and open MotoTrack data-entry form/session.
- **Task (Operations Clerk):** Enter/find rider and operating date.
- **Decision (Operations Clerk/System):** Rider and source group exist?
  - **No:** Clerk registers/requests rider setup (retrieve/create RIDERS/SOURCE_GROUP reference) -> return to entry.
  - **Yes:** continue.
- **Task (Operations Clerk):** Enter DAILY_OPERATIONS values (revenue, distance, duration, idle, fuel/electric, maintenance KES).
- **Task (MotoTrack System):** Validate data (NOT NULL keys, valid date, non-negative numbers, group/cost consistency, unique rider-group-date).
- **Decision (MotoTrack System):** Valid and allowed by security rule?
  - **No (denied/invalid):** System rejects change with clear message; system logs DENIED attempt in audit log; Clerk corrects data. (loop back)
  - **Yes:** continue.
- **Task (MotoTrack System):** Insert/update DAILY_OPERATIONS record.
- **Task (MotoTrack System):** Write ALLOWED audit log entry.
- **Decision (Operations Clerk):** Maintenance event occurred?
  - **Yes:** Clerk records MAINTENANCE_EVENTS (type, amount, date, description); System stores event.
  - **No:** skip.
- **Task (MotoTrack System):** Calculate total cost and daily profit (PL/SQL function/package) and refresh report views.
- **Task (Fleet Manager):** Review daily/rider/group report.
- **Decision (Fleet Manager):** Profit/cost abnormal?
  - **Yes:** Request follow-up (verify data, contact rider/workshop, cost-control action).
  - **No:** Confirm record complete.
- **End event:** Daily performance recorded, audited, and available for decision-making.

### Modeling notes
- Show **message/sequence flow** from Rider to Clerk, Clerk to System, System to Manager.
- Show **data stores/tables touched**: RIDERS, SOURCE_GROUP, DAILY_OPERATIONS, MAINTENANCE_EVENTS, AUDIT_LOG, reporting views.
- Mark every data-generating activity with a `<<data>>` note or stereotype.

## 4. Data-Generating Activities

| Activity | Data action | Table(s) | Information generated/used |
|---|---|---|---|
| Register/confirm rider | Retrieve / Create | `RIDERS`, `SOURCE_GROUP` | Uses rider code and group code; creates rider record only when a new rider is needed. |
| Enter daily operation | Create | `DAILY_OPERATIONS` | Generates a rider-day record: operating date, distance, duration, idle time, revenue, fuel/electric measures, maintenance total. |
| Correct existing daily operation | Update | `DAILY_OPERATIONS` | Updates incorrect measures while preserving rider/group/date identity; old/new values are summarized for audit. |
| Validate record | Retrieve / Validate | `DAILY_OPERATIONS`, constraints, security function | Uses keys, CHECK constraints, unique business key, and weekday/holiday rule; generates pass/fail result. |
| Log attempt | Create | `MOTOTRACK_SECURITY_AUDIT` / `AUDIT_LOG` | Generates audit row: user, date/time, table, operation, status (ALLOWED/DENIED), error or key details. |
| Record maintenance event | Create | `MAINTENANCE_EVENTS`, `MAINTENANCE_TYPE` | Generates event-level maintenance detail: rider, date, type, amount, description, odometer; uses maintenance type lookup. |
| Calculate profit/report | Retrieve / Derive | `DAILY_OPERATIONS`, views (`VW_DAILY_PERFORMANCE`, `VW_RIDER_SUMMARY`, `VW_DAILY_TOTALS`) | Uses stored measures to derive total cost, profit, complete-day totals, and rider/group summaries. |
| Delete/archive restricted record (exception) | Delete / Archive attempt | protected table + audit table | Normally denied by rule; if attempted, generates denied audit record and no business-data deletion. |

## 5. One-Page Explanation

### How the process begins and progresses
The process begins when a motorcycle taxi rider finishes a workday and submits the day's operating summary to the operations clerk. The clerk opens the MotoTrack system, confirms the rider and source group, and enters the daily values into the `DAILY_OPERATIONS` record. The MotoTrack system validates the entry against business rules and constraints. If the record is valid and allowed, it is stored and the system records an audit entry. If maintenance happened, the clerk records a separate maintenance event. The system then calculates profit and exposes the result through reporting views for management review.

### What each actor does
The rider supplies the source operational facts. The operations clerk captures and corrects data. The maintenance provider supplies repair details when service occurs. The MotoTrack system enforces rules, stores data, calculates financial results, and logs attempts. The fleet manager reviews reports and decides whether action is needed. Power BI presents the same approved view data for visual monitoring.

### How decisions are made
The first decision checks whether the rider/group reference exists; missing references must be resolved before recording daily facts. The system decision checks validity and security: keys must exist, numeric values must be non-negative, fuel/electric fields must match the group, rider-group-date must be unique, and restricted weekday/holiday DML is blocked by PL/SQL triggers. The manager decision checks whether profit or costs are abnormal, such as negative/low profit or unusually high maintenance/fuel cost, triggering follow-up.

### How information moves
Information moves from rider to clerk as a daily summary, from clerk to Oracle as structured DML, from Oracle constraints/triggers/functions back to clerk as accept/reject messages, from stored tables to views/package outputs as calculated performance data, and from views to manager/Power BI as reports. Audit information moves from trigger execution into the audit log for every allowed or denied attempt.

### How the process supports operations and management decision-making
Operationally, the process standardizes daily capture, prevents invalid records, and preserves an auditable history of changes. For management, it converts raw daily inputs into profit, cost, and trend indicators by rider, date, and source group. Managers can identify unprofitable days, compare fuel and electric groups, monitor maintenance impact, and act on evidence rather than informal estimates.

## 6. Publishing Checklist (Required)

- Draw the diagram manually in Lucidchart (or draw.io): https://www.lucidchart.com/ or https://app.diagrams.net/
- Do not use AI-generated diagram images or AI-generated imported diagram code.
- Publish/share the diagram and set access to "Anyone with the link can view".
- Test the link in an incognito/private window.
- Put the final published link in this README and in submission documentation.
- Export evidence files into this folder as `business_process.png` and `business_process.pdf` (screenshot/PDF does not replace the published link).
