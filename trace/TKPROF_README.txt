Name: Irakiza Blaise
Student ID: 29289
Group: I
Project: MotoTrack

SQL Trace and TKPROF evidence:

1. Connect as BLAISE_ADMIN to I_29289_BLAISE_MOTOTRACK_DB.
2. Run @trace/run_phase6_trace.sql. This produces two trace files with the
   identifiers PHASE6_ALLOWED and PHASE6_FILTERED.
3. Find the trace directory with:
   SELECT value FROM v$diag_info WHERE name = 'Diag Trace';
4. Format both files from the repository root with:
   powershell -ExecutionPolicy Bypass -File trace\generate_tkprof.ps1 -TraceDirectory "<diag trace folder>" -OutputDirectory trace
5. The script creates trace\phase6_allowed.prf and trace\phase6_filtered.prf
   using sort=(exeela,fchela) and sys=no.
6. Compare parse, execute and fetch counts and elapsed times in those two
   files, then record the measured numbers in docs/phase6_report.pdf.
7. Do not publish raw trace files containing sensitive values in source control.
