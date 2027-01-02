-- Course 07 / Lesson 05 / BOOK-005 / Find missing links
-- Reference answers for 05-A. Read the lesson before comparing solutions.
-- Approved Oracle 23ai Free practice only. Verify login and current schema
-- SQL_LAB and PDB FREEPDB1. Stop on mismatch, error or unexpected output.
-- Each statement stands alone. Only DUAL supplies fictional input.
-- No setup, cleanup or transaction commands. Reset inputs before each case.

-- V1 and V2. Book list, method 1. A real link always has a book ID.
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
),
test_book_authors (book_id, author_id) AS (
    SELECT 101, 1 FROM dual
    UNION ALL
    SELECT 101, 2 FROM dual
    UNION ALL
    SELECT 102, 1 FROM dual
    UNION ALL
    SELECT 103, 2 FROM dual
    UNION ALL
    SELECT 104, 3 FROM dual
    UNION ALL
    SELECT 106, 3 FROM dual
)
SELECT
    b.book_id,
    b.title
FROM test_books b
LEFT JOIN test_book_authors ba
    ON ba.book_id = b.book_id
WHERE ba.book_id IS NULL
ORDER BY b.book_id ASC;

-- V1 and V2. Book list, method 2. One matching row is enough to exclude a book.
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
),
test_book_authors (book_id, author_id) AS (
    SELECT 101, 1 FROM dual
    UNION ALL
    SELECT 101, 2 FROM dual
    UNION ALL
    SELECT 102, 1 FROM dual
    UNION ALL
    SELECT 103, 2 FROM dual
    UNION ALL
    SELECT 104, 3 FROM dual
    UNION ALL
    SELECT 106, 3 FROM dual
)
SELECT
    b.book_id,
    b.title
FROM test_books b
WHERE NOT EXISTS (
    SELECT 1
    FROM test_book_authors ba
    WHERE ba.book_id = b.book_id
)
ORDER BY b.book_id ASC;

-- V2 only. Keep the original book list and send this separate author list.
WITH test_authors (author_id, author_name) AS (
    SELECT 1, 'Aki' FROM dual
    UNION ALL
    SELECT 2, 'Ren' FROM dual
    UNION ALL
    SELECT 3, 'Sora' FROM dual
    UNION ALL
    SELECT 4, 'Yui' FROM dual
),
test_book_authors (book_id, author_id) AS (
    SELECT 101, 1 FROM dual
    UNION ALL
    SELECT 101, 2 FROM dual
    UNION ALL
    SELECT 102, 1 FROM dual
    UNION ALL
    SELECT 103, 2 FROM dual
    UNION ALL
    SELECT 104, 3 FROM dual
    UNION ALL
    SELECT 106, 3 FROM dual
)
SELECT
    a.author_id,
    a.author_name
FROM test_authors a
WHERE NOT EXISTS (
    SELECT 1
    FROM test_book_authors ba
    WHERE ba.author_id = a.author_id
)
ORDER BY a.author_id ASC;
