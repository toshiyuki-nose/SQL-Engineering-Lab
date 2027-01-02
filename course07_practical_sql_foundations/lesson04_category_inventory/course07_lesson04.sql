-- Course 07 / Lesson 04 / BOOK-004 / Count titles and copies
-- Reference answers for 04-A. Read the lesson before comparing solutions.
-- Approved Oracle 23ai Free practice only. Verify login and current schema
-- SQL_LAB and PDB FREEPDB1. Stop on mismatch, error or unexpected output.
-- Each statement stands alone. Only DUAL supplies fictional input.
-- No setup, cleanup or transaction commands. Reset inputs before each case.

-- V1. Only categories with books.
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
test_categories (category_id, category_name) AS (
    SELECT 10, '地理' FROM dual
    UNION ALL
    SELECT 20, '自然' FROM dual
    UNION ALL
    SELECT 30, '気象' FROM dual
    UNION ALL
    SELECT 40, '歴史' FROM dual
)
SELECT
    c.category_id,
    c.category_name,
    COUNT(b.book_id) AS registered_books,
    SUM(b.stock) AS known_copies,
    COUNT(b.book_id) - COUNT(b.stock) AS unknown_books
FROM test_categories c
INNER JOIN test_books b
    ON b.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_id ASC;

-- V2. An empty shelf has zero books. A shelf with only unknown counts has an unknown sum.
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
test_categories (category_id, category_name) AS (
    SELECT 10, '地理' FROM dual
    UNION ALL
    SELECT 20, '自然' FROM dual
    UNION ALL
    SELECT 30, '気象' FROM dual
    UNION ALL
    SELECT 40, '歴史' FROM dual
)
SELECT
    c.category_id,
    c.category_name,
    COUNT(b.book_id) AS registered_books,
    CASE
        WHEN COUNT(b.book_id) = 0 THEN 0
        ELSE SUM(b.stock)
    END AS known_copies,
    COUNT(b.book_id) - COUNT(b.stock) AS unknown_books
FROM test_categories c
LEFT JOIN test_books b
    ON b.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_id ASC;
