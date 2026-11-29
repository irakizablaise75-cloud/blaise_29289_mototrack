-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Capture Phase V object compilation status and PDB name.

SET SERVEROUTPUT ON
SET DEFINE ON
SET ECHO ON
SET PAGESIZE 200
SET LINESIZE 200
SET TRIMSPOOL ON
DEFINE project_root = C:\Users\IB\Downloads\MotoTrack_Oracle_PL_SQL_Project\MotoTrack_Oracle_PL_SQL_Project
SPOOL &project_root.\tests\results\01_object_compilation.txt

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       object_type, object_name, status
FROM all_objects
WHERE owner = SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA')
  AND (object_name LIKE 'PKG_MOTOTRACK_PHASE5%'
    OR object_name LIKE 'PRC_%'
    OR object_name LIKE 'FN_%'
    OR object_name LIKE 'MOTOTRACK_PHASE5%')
ORDER BY object_type, object_name;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       COUNT(*) AS compilation_errors
FROM all_errors
WHERE owner = SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA');

SPOOL OFF
