-- Name: Irakiza Blaise
-- Student ID: 29289
-- Group: I
-- Project: MotoTrack
-- Purpose: Demonstrate that a user without the required privileges is blocked.
-- Run after plsql/triggers/04_security_roles.sql and
-- plsql/triggers/05_phase6_test_users.sql.

DEFINE connect_identifier = //192.168.56.1:1521/i_29289_blaise_mototrack_db
DEFINE blocked_user = mototrack_blocked_user

WHENEVER SQLERROR CONTINUE
SPOOL "C:\Users\IB\Downloads\MotoTrack_Oracle_PL_SQL_Project\MotoTrack_Oracle_PL_SQL_Project\tests\results\03_phase6_privilege_test.txt" REPLACE

PROMPT Privileged session before the test:
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV', 'SESSION_USER') AS session_user
FROM dual;

ACCEPT blocked_password CHAR HIDE PROMPT 'Password for MOTOTRACK_BLOCKED_USER: '
CONNECT &blocked_user/&blocked_password@&connect_identifier

PROMPT Low-privilege session:
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV', 'SESSION_USER') AS session_user
FROM dual;

SELECT granted_role
FROM user_role_privs
ORDER BY granted_role;

PROMPT Expected to fail with ORA-00942 or ORA-01031:
SELECT * FROM BLAISE_ADMIN.riders WHERE ROWNUM = 1;

PROMPT Expected to fail with ORA-00942 or ORA-01031:
INSERT INTO BLAISE_ADMIN.riders (rider_code)
VALUES ('PHASE6_NO_PRIVILEGE_TEST');

ROLLBACK;

PROMPT Expected to fail with ORA-00942 or ORA-01031:
SELECT COUNT(*) FROM BLAISE_ADMIN.mototrack_security_audit;

SPOOL OFF
