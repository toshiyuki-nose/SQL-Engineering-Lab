-- Lab: course01_lesson05_cleanup | DROP | SQL*Plus from lesson directory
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
/*
==============================================================================
SQL-Engineering-Lab

Course 01 - Oracle Environment
Lesson 05 - Creating Your First Database Objects

File
----
course01_lesson05_cleanup.sql

Purpose
-------
Remove the objects created by Lesson 05 so that the exercise can be
executed again from the beginning.

Execute as:

    SQL_LAB @ FREEPDB1

==============================================================================
*/

PROMPT
PROMPT ============================================================
PROMPT SQL-Engineering-Lab
PROMPT Course 01 - Lesson 05
PROMPT Cleanup
PROMPT ============================================================
PROMPT

SET ECHO ON
SET FEEDBACK ON

-------------------------------------------------------------------------------
-- Step 1
-- Verify the current session
-------------------------------------------------------------------------------

PROMPT
PROMPT === Session Context ===
PROMPT

SHOW USER
SHOW CON_NAME

-------------------------------------------------------------------------------
-- Step 2
-- Display the object before cleanup
-------------------------------------------------------------------------------

PROMPT
PROMPT === Object Before Cleanup ===
PROMPT

COLUMN OBJECT_NAME FORMAT A30
COLUMN OBJECT_TYPE FORMAT A20

SELECT
    object_name,
    object_type
FROM user_objects
WHERE object_name = 'LEARNING_TOPICS';

-------------------------------------------------------------------------------
-- Step 3
-- Drop LEARNING_TOPICS
-------------------------------------------------------------------------------

PROMPT
PROMPT === Dropping LEARNING_TOPICS ===
PROMPT

DECLARE
    matching_rows NUMBER;
    total_rows NUMBER;
    cols NUMBER;
BEGIN
    SELECT COUNT(*) INTO cols FROM user_tab_columns WHERE table_name = 'LEARNING_TOPICS';
    SELECT COUNT(*), COUNT(CASE WHEN
        (topic_id = 1 AND topic_name = 'SQL Basics' AND status = 'READY')
        OR (status = 'PLANNED' AND (
            (topic_id = 2 AND topic_name = 'SELECT') OR
            (topic_id = 3 AND topic_name = 'Filtering') OR
            (topic_id = 4 AND topic_name = 'Sorting') OR
            (topic_id = 5 AND topic_name = 'Joins')
        )) THEN 1 END)
    INTO total_rows, matching_rows FROM learning_topics;
    IF cols <> 4 OR total_rows <> 5 OR matching_rows <> 5 THEN
        RAISE_APPLICATION_ERROR(-20097, 'Unexpected learning data. Preserve LEARNING_TOPICS.');
    END IF;
END;
/
DROP TABLE learning_topics;

-------------------------------------------------------------------------------
-- Step 4
-- Verify cleanup
-------------------------------------------------------------------------------

PROMPT
PROMPT === Verify Cleanup ===
PROMPT

SELECT
    object_name,
    object_type
FROM user_objects
WHERE object_name = 'LEARNING_TOPICS';

-------------------------------------------------------------------------------
-- Completion
-------------------------------------------------------------------------------

PROMPT
PROMPT ============================================================
PROMPT Cleanup completed.
PROMPT
PROMPT LEARNING_TOPICS should no longer exist.
PROMPT
PROMPT course01_lesson05.sql can now be executed again.
PROMPT ============================================================

WHENEVER SQLERROR CONTINUE NONE
WHENEVER OSERROR CONTINUE NONE
