-- Course 07 / Lesson 01 / BOOK-001 / Reference answers for 01-A
-- Compare only after drafting both versions. Each statement stands alone.
-- Approved Oracle 23ai Free practice only. Verify login and current schema
-- SQL_LAB and PDB FREEPDB1. Stop on mismatch, error or unexpected output.
-- Fictional rows from DUAL only. No setup, cleanup or transaction commands.
-- For 01-B through 01-E, apply one lesson variant to BOTH fresh input blocks.

-- V1. A recorded zero means someone already counted the copies.
WITH test_books (book_id, title, stock) AS (
    SELECT 101, 'Maps',    3 FROM dual
    UNION ALL
    SELECT 102, 'Rivers',  2 FROM dual
    UNION ALL
    SELECT 103, 'Stars',   0 FROM dual
    UNION ALL
    SELECT 104, 'Clouds',  CAST(NULL AS NUMBER) FROM dual
    UNION ALL
    SELECT 105, 'Forests', 4 FROM dual
    UNION ALL
    SELECT 106, 'Islands', 2 FROM dual
)
SELECT
    book_id,
    title,
    stock
FROM test_books
WHERE stock IS NULL
ORDER BY book_id ASC;

-- V2. Either missing field triggers one check for this book.
WITH test_books (book_id, title, stock) AS (
    SELECT 101, 'Maps',    3 FROM dual
    UNION ALL
    SELECT 102, 'Rivers',  2 FROM dual
    UNION ALL
    SELECT 103, 'Stars',   0 FROM dual
    UNION ALL
    SELECT 104, 'Clouds',  CAST(NULL AS NUMBER) FROM dual
    UNION ALL
    SELECT 105, 'Forests', 4 FROM dual
    UNION ALL
    SELECT 106, 'Islands', 2 FROM dual
)
SELECT
    book_id,
    title,
    stock
FROM test_books
WHERE stock IS NULL
   OR title IS NULL
ORDER BY book_id ASC;
