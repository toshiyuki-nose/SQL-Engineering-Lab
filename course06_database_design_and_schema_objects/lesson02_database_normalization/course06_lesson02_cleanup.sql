-- Lab: course06_lesson02_cleanup | DROP | SQL*Plus from lesson directory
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
-- Optional. Inspect USER_TABLES and the contents of all five tables first.
-- Only for the disposable schema used for this lesson. No CASCADE.
DECLARE
    tables_found NUMBER;
BEGIN
    SELECT COUNT(*) INTO tables_found FROM user_tables
    WHERE table_name IN ('C06L02_BOOK_AUTHORS','C06L02_BOOKS',
                         'C06L02_AUTHORS','C06L02_CATEGORIES','C06L02_FLAT');
    IF tables_found <> 5 THEN
        RAISE_APPLICATION_ERROR(-20099, 'Incomplete table set. Review before cleanup.');
    END IF;
END;
/
DROP TABLE c06l02_book_authors;
DROP TABLE c06l02_books;
DROP TABLE c06l02_authors;
DROP TABLE c06l02_categories;
DROP TABLE c06l02_flat;

WHENEVER SQLERROR CONTINUE NONE
WHENEVER OSERROR CONTINUE NONE
