-- Course 07 / Lesson 03 / BOOK-003 / Search the right shelf
-- Reference answers for 03-A. Read the lesson before comparing solutions.
-- Approved Oracle 23ai Free practice only. Verify login and current schema
-- SQL_LAB and PDB FREEPDB1. Stop on mismatch, error or unexpected output.
-- Each statement stands alone. Only DUAL supplies fictional input.
-- No setup, cleanup or transaction commands. Reset inputs before each case.

-- V1. Use only the approved literal for A-E or H. Reject F and G before SQL.
-- The expected comparison is case sensitive. Check case E before sign-off.
WITH test_books (book_id, title, subtitle, stock, category_id) AS (
    SELECT 101, 'Maps', 'River Guide', 3, 10 FROM dual
    UNION ALL
    SELECT 102, 'Rivers', 'River Atlas', 2, 10 FROM dual
    UNION ALL
    SELECT 103, 'Stars', 'Rivers', 0, 20 FROM dual
    UNION ALL
    SELECT 104, 'Clouds', CAST(NULL AS VARCHAR2(100)), CAST(NULL AS NUMBER), 30 FROM dual
    UNION ALL
    SELECT 105, 'Forests', NULL, 4, 20 FROM dual
    UNION ALL
    SELECT 106, 'Islands', 'Hidden Rivers', 2, 10 FROM dual
),
search_input (term) AS (
    SELECT 'River' FROM dual
)
SELECT
    b.book_id,
    b.title,
    b.subtitle,
    b.category_id
FROM test_books b
CROSS JOIN search_input s
WHERE b.category_id = 10
  AND b.title LIKE s.term || '%'
ORDER BY b.book_id ASC;

-- V2. Use only the approved literal for A-E or H. Reject F and G before SQL.
-- The expected comparison is case sensitive. Check case E before sign-off.
WITH test_books (book_id, title, subtitle, stock, category_id) AS (
    SELECT 101, 'Maps', 'River Guide', 3, 10 FROM dual
    UNION ALL
    SELECT 102, 'Rivers', 'River Atlas', 2, 10 FROM dual
    UNION ALL
    SELECT 103, 'Stars', 'Rivers', 0, 20 FROM dual
    UNION ALL
    SELECT 104, 'Clouds', CAST(NULL AS VARCHAR2(100)), CAST(NULL AS NUMBER), 30 FROM dual
    UNION ALL
    SELECT 105, 'Forests', NULL, 4, 20 FROM dual
    UNION ALL
    SELECT 106, 'Islands', 'Hidden Rivers', 2, 10 FROM dual
),
search_input (term) AS (
    SELECT 'River' FROM dual
)
SELECT
    b.book_id,
    b.title,
    b.subtitle,
    b.category_id
FROM test_books b
CROSS JOIN search_input s
WHERE b.category_id = 10
  AND (
        b.title LIKE '%' || s.term || '%'
        OR b.subtitle LIKE '%' || s.term || '%'
    )
ORDER BY b.book_id ASC;
