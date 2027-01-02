-- Course 07 / Lesson 02 / BOOK-002 / Prioritize reorders
-- Reference answers for 02-A. Read the lesson before comparing solutions.
-- Approved Oracle 23ai Free practice only. Verify login and current schema
-- SQL_LAB and PDB FREEPDB1. Stop on mismatch, error or unexpected output.
-- Each statement stands alone. Only DUAL supplies fictional input.
-- No setup, cleanup or transaction commands. Reset inputs before each case.

-- V1. Keep the threshold exclusive.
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
WHERE stock IS NOT NULL
  AND stock < 3
ORDER BY stock ASC, book_id ASC;

-- V2. Include exactly three copies. Preserve the tie breaker.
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
WHERE stock IS NOT NULL
  AND stock <= 3
ORDER BY stock ASC, book_id ASC;
