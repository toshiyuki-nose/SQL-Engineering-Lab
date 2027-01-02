-- Lab: course02_lesson02_cleanup | DROP | SQL*Plus from lesson directory
-- Use a fresh dedicated session. Read the lesson before running this file.
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
WHENEVER OSERROR EXIT FAILURE ROLLBACK
SET AUTOCOMMIT OFF
SET SQLBLANKLINES ON
BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'SQL_LAB'
       OR SYS_CONTEXT('USERENV','CURRENT_SCHEMA') <> 'SQL_LAB'
       OR SYS_CONTEXT('USERENV','CON_NAME') <> 'FREEPDB1'
       OR SYS_CONTEXT('USERENV','ISDBA') <> 'FALSE' THEN
        RAISE_APPLICATION_ERROR(-20090, 'Use the dedicated SQL_LAB session in FREEPDB1.');
    END IF;
END;
/
SET DEFINE ON
SET VERIFY OFF
ACCEPT lab_confirm NUMBER DEFAULT 0 PROMPT 'Permanent change. Type 1 only after checking targets and backup (default 0): '
BEGIN
    IF &lab_confirm <> 1 THEN
        RAISE_APPLICATION_ERROR(-20091, 'Cancelled before changes.');
    END IF;
END;
/
UNDEFINE lab_confirm
DECLARE
    cols NUMBER;
    known NUMBER;
    rows_ok NUMBER;
BEGIN
    SELECT COUNT(*), COUNT(CASE WHEN column_name IN
        ('BOOK_ID','TITLE','CATEGORY','PRICE','STOCK','PUBLISHED_YEAR','SUBTITLE')
        THEN 1 END)
    INTO cols, known FROM user_tab_columns WHERE table_name = 'BOOKS';
    SELECT COUNT(*) INTO rows_ok FROM books
    WHERE book_id BETWEEN 1001 AND 1015 AND category IS NOT NULL;
    IF cols NOT IN (6,7) OR known <> cols OR rows_ok <> 15 THEN
        RAISE_APPLICATION_ERROR(-20092, 'Expected Course 02 BOOKS. Stop and inspect the schema.');
    END IF;
    SELECT COUNT(*) INTO rows_ok FROM books;
    IF rows_ok <> 15 THEN
        RAISE_APPLICATION_ERROR(-20093, 'Unexpected BOOKS rows. Preserve existing data.');
    END IF;
END;
/
/*
==============================================================================
SQL-Engineering-Lab

Course 02 - SQL Fundamentals
Lesson 02 - Filtering Rows

File
----
course02_lesson02_cleanup.sql

Purpose
-------
Remove the BOOKS table when you intentionally want to reset the
Book Store dataset.

Execute as:

    SQL_LAB @ FREEPDB1

Important
---------
BOOKS is reused by later Course 02 lessons.

Do NOT run this script after every Lesson 02 exercise.

Use it only when you want to test course02_lesson02_setup.sql again from a clean state.

==============================================================================
*/

PROMPT
PROMPT ============================================================
PROMPT SQL-Engineering-Lab
PROMPT Course 02 - Lesson 02
PROMPT BOOKS Cleanup
PROMPT ============================================================
PROMPT

SET ECHO ON
SET FEEDBACK ON

-------------------------------------------------------------------------------
-- Step 1
-- Verify the current session
-------------------------------------------------------------------------------

PROMPT
PROMPT === Step 1: Session Context ===
PROMPT

SHOW USER
SHOW CON_NAME

-------------------------------------------------------------------------------
-- Step 2
-- Verify BOOKS before cleanup
-------------------------------------------------------------------------------

PROMPT
PROMPT === Step 2: BOOKS Before Cleanup ===
PROMPT

SELECT
    table_name,
    tablespace_name
FROM user_tables
WHERE table_name = 'BOOKS';

-------------------------------------------------------------------------------
-- Step 3
-- Drop BOOKS
-------------------------------------------------------------------------------

PROMPT
PROMPT === Step 3: Drop BOOKS ===
PROMPT

DROP TABLE books;

-------------------------------------------------------------------------------
-- Step 4
-- Verify cleanup
-------------------------------------------------------------------------------

PROMPT
PROMPT === Step 4: Verify Cleanup ===
PROMPT

SELECT
    table_name
FROM user_tables
WHERE table_name = 'BOOKS';

PROMPT
PROMPT ============================================================
PROMPT Cleanup completed.
PROMPT
PROMPT BOOKS should no longer exist.
PROMPT Run course02_lesson02_setup.sql to recreate the dataset.
PROMPT ============================================================

WHENEVER SQLERROR CONTINUE NONE
WHENEVER OSERROR CONTINUE NONE
