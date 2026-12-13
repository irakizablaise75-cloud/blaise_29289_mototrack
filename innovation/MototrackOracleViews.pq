// =====================================================================
// MotoTrack - Oracle PDB to Power BI source template
// Student: Irakiza Blaise | ID: 29289 | Group: I
// Project: MotoTrack | PDB: I_29289_BLAISE_MOTOTRACK_DB
//
// How to use:
//   1. Power BI Desktop > Home > Transform data > New source > Blank query.
//   2. Open Advanced Editor and paste this query.
//   3. Replace <PDB_SERVICE_NAME> (TNS alias or host:port/service) and,
//      if needed, <SCHEMA> (default BLAISE_ADMIN).
//   4. Rename the query VW_DAILY_PERFORMANCE.
//   5. Duplicate the query and change ViewName for each additional view:
//        VW_PBI_RIDER_DIM
//        VW_PBI_GROUP_DIM
//        VW_MAINTENANCE_SUMMARY
//        VW_PBI_SECURITY_AUDIT
//   6. Never hard-code a password in this file.
//
// Expected Oracle objects come from:
//   database/ddl/04_views.sql
//   innovation/sql/00_powerbi_objects.sql
// =====================================================================
let
    Server   = "<PDB_SERVICE_NAME>",
    Schema   = "<SCHEMA>",
    ViewName = "VW_DAILY_PERFORMANCE",
    Source   = Oracle.Database(Server),
    Data     = Value.NativeQuery(
                   Source,
                   "SELECT * FROM " & Schema & "." & ViewName
               )
in
    Data

// Alternative without native SQL (schema and view names are stored uppercase
// because the Oracle objects are unquoted):
//
// let
//     Server = "<PDB_SERVICE_NAME>",
//     Source = Oracle.Database(Server, [HierarchicalNavigation = true]),
//     Data   = Source{[Schema = "<SCHEMA>", Item = "VW_DAILY_PERFORMANCE"]}[Data]
// in
//     Data
