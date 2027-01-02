-- Course 07 / Lesson 06 / BOOK-006 / Reconcile the monthly stocktake
-- Reference answers for 06-A. Read the lesson before comparing solutions.
-- Approved Oracle 23ai Free practice only. Verify login and current schema
-- SQL_LAB and PDB FREEPDB1. Stop on mismatch, error or unexpected output.
-- Each statement stands alone. Only DUAL supplies fictional input.
-- No setup, cleanup or transaction commands. Reset inputs before each case.

-- V1.1 Buyer list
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
checks_by_book AS (
    SELECT
        b.book_id,
        b.title,
        b.stock,
        b.category_id,
        RTRIM(
            CASE WHEN b.stock IS NULL THEN 'STOCK, ' END
            || CASE WHEN b.title IS NULL THEN 'TITLE, ' END,
            ', '
        ) AS reasons
    FROM test_books b
),
classified AS (
    SELECT
        DATE '2026-03-31' AS as_of_date,
        book_id,
        title,
        stock,
        category_id,
        reasons,
        CASE
            WHEN reasons IS NOT NULL THEN 'REVIEW'
            WHEN stock <= 3 THEN 'REORDER'
            ELSE 'OTHER'
        END AS bucket
    FROM checks_by_book
)
SELECT
    as_of_date,
    book_id,
    title,
    stock
FROM classified
WHERE bucket = 'REORDER'
ORDER BY stock ASC, book_id ASC;

-- V1.2 Shelf checks with every reason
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
checks_by_book AS (
    SELECT
        b.book_id,
        b.title,
        b.stock,
        b.category_id,
        RTRIM(
            CASE WHEN b.stock IS NULL THEN 'STOCK, ' END
            || CASE WHEN b.title IS NULL THEN 'TITLE, ' END,
            ', '
        ) AS reasons
    FROM test_books b
),
classified AS (
    SELECT
        DATE '2026-03-31' AS as_of_date,
        book_id,
        title,
        stock,
        category_id,
        reasons,
        CASE
            WHEN reasons IS NOT NULL THEN 'REVIEW'
            WHEN stock <= 3 THEN 'REORDER'
            ELSE 'OTHER'
        END AS bucket
    FROM checks_by_book
)
SELECT
    as_of_date,
    book_id,
    title,
    stock,
    reasons
FROM classified
WHERE bucket = 'REVIEW'
ORDER BY book_id ASC;

-- V1.3 Excluded books for reconciliation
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
checks_by_book AS (
    SELECT
        b.book_id,
        b.title,
        b.stock,
        b.category_id,
        RTRIM(
            CASE WHEN b.stock IS NULL THEN 'STOCK, ' END
            || CASE WHEN b.title IS NULL THEN 'TITLE, ' END,
            ', '
        ) AS reasons
    FROM test_books b
),
classified AS (
    SELECT
        DATE '2026-03-31' AS as_of_date,
        book_id,
        title,
        stock,
        category_id,
        reasons,
        CASE
            WHEN reasons IS NOT NULL THEN 'REVIEW'
            WHEN stock <= 3 THEN 'REORDER'
            ELSE 'OTHER'
        END AS bucket
    FROM checks_by_book
)
SELECT
    as_of_date,
    book_id,
    'STOCK_ABOVE_3' AS reason
FROM classified
WHERE bucket = 'OTHER'
ORDER BY book_id ASC;

-- V1.4 Manager summary with one grand total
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
),
checks_by_book AS (
    SELECT
        b.book_id,
        b.title,
        b.stock,
        b.category_id,
        RTRIM(
            CASE WHEN b.stock IS NULL THEN 'STOCK, ' END
            || CASE WHEN b.title IS NULL THEN 'TITLE, ' END,
            ', '
        ) AS reasons
    FROM test_books b
),
classified AS (
    SELECT
        DATE '2026-03-31' AS as_of_date,
        book_id,
        title,
        stock,
        category_id,
        reasons,
        CASE
            WHEN reasons IS NOT NULL THEN 'REVIEW'
            WHEN stock <= 3 THEN 'REORDER'
            ELSE 'OTHER'
        END AS bucket
    FROM checks_by_book
)
SELECT
    DATE '2026-03-31' AS as_of_date,
    c.category_id,
    CASE
        WHEN GROUPING(c.category_id) = 1 THEN 'TOTAL'
        ELSE c.category_name
    END AS category_name,
    COUNT(x.book_id) AS registered_books,
    COUNT(CASE WHEN x.bucket = 'REORDER' THEN 1 END) AS reorder_count,
    COUNT(CASE WHEN x.bucket = 'REVIEW' THEN 1 END) AS review_count,
    COUNT(CASE WHEN x.bucket = 'OTHER' THEN 1 END) AS other_count,
    CASE
        WHEN COUNT(x.book_id) = 0 THEN 0
        ELSE SUM(x.stock)
    END AS known_copies,
    COUNT(x.book_id) - COUNT(x.stock) AS unknown_books
FROM test_categories c
LEFT JOIN classified x
    ON x.category_id = c.category_id
GROUP BY GROUPING SETS ((c.category_id, c.category_name), ())
ORDER BY c.category_id ASC NULLS LAST;

-- V2.1 Buyer list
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
),
checks_by_book AS (
    SELECT
        b.book_id,
        b.title,
        b.stock,
        b.category_id,
        RTRIM(
            CASE WHEN b.stock IS NULL THEN 'STOCK, ' END
            || CASE WHEN b.title IS NULL THEN 'TITLE, ' END
            || CASE
                WHEN NOT EXISTS (
                    SELECT 1
                    FROM test_book_authors ba
                    WHERE ba.book_id = b.book_id
                ) THEN 'AUTHOR, '
            END,
            ', '
        ) AS reasons
    FROM test_books b
),
classified AS (
    SELECT
        DATE '2026-03-31' AS as_of_date,
        book_id,
        title,
        stock,
        category_id,
        reasons,
        CASE
            WHEN reasons IS NOT NULL THEN 'REVIEW'
            WHEN stock <= 3 THEN 'REORDER'
            ELSE 'OTHER'
        END AS bucket
    FROM checks_by_book
)
SELECT
    as_of_date,
    book_id,
    title,
    stock
FROM classified
WHERE bucket = 'REORDER'
ORDER BY stock ASC, book_id ASC;

-- V2.2 Shelf checks with every reason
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
),
checks_by_book AS (
    SELECT
        b.book_id,
        b.title,
        b.stock,
        b.category_id,
        RTRIM(
            CASE WHEN b.stock IS NULL THEN 'STOCK, ' END
            || CASE WHEN b.title IS NULL THEN 'TITLE, ' END
            || CASE
                WHEN NOT EXISTS (
                    SELECT 1
                    FROM test_book_authors ba
                    WHERE ba.book_id = b.book_id
                ) THEN 'AUTHOR, '
            END,
            ', '
        ) AS reasons
    FROM test_books b
),
classified AS (
    SELECT
        DATE '2026-03-31' AS as_of_date,
        book_id,
        title,
        stock,
        category_id,
        reasons,
        CASE
            WHEN reasons IS NOT NULL THEN 'REVIEW'
            WHEN stock <= 3 THEN 'REORDER'
            ELSE 'OTHER'
        END AS bucket
    FROM checks_by_book
)
SELECT
    as_of_date,
    book_id,
    title,
    stock,
    reasons
FROM classified
WHERE bucket = 'REVIEW'
ORDER BY book_id ASC;

-- V2.3 Excluded books for reconciliation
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
),
checks_by_book AS (
    SELECT
        b.book_id,
        b.title,
        b.stock,
        b.category_id,
        RTRIM(
            CASE WHEN b.stock IS NULL THEN 'STOCK, ' END
            || CASE WHEN b.title IS NULL THEN 'TITLE, ' END
            || CASE
                WHEN NOT EXISTS (
                    SELECT 1
                    FROM test_book_authors ba
                    WHERE ba.book_id = b.book_id
                ) THEN 'AUTHOR, '
            END,
            ', '
        ) AS reasons
    FROM test_books b
),
classified AS (
    SELECT
        DATE '2026-03-31' AS as_of_date,
        book_id,
        title,
        stock,
        category_id,
        reasons,
        CASE
            WHEN reasons IS NOT NULL THEN 'REVIEW'
            WHEN stock <= 3 THEN 'REORDER'
            ELSE 'OTHER'
        END AS bucket
    FROM checks_by_book
)
SELECT
    as_of_date,
    book_id,
    'STOCK_ABOVE_3' AS reason
FROM classified
WHERE bucket = 'OTHER'
ORDER BY book_id ASC;

-- V2.4 Manager summary with one grand total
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
),
checks_by_book AS (
    SELECT
        b.book_id,
        b.title,
        b.stock,
        b.category_id,
        RTRIM(
            CASE WHEN b.stock IS NULL THEN 'STOCK, ' END
            || CASE WHEN b.title IS NULL THEN 'TITLE, ' END
            || CASE
                WHEN NOT EXISTS (
                    SELECT 1
                    FROM test_book_authors ba
                    WHERE ba.book_id = b.book_id
                ) THEN 'AUTHOR, '
            END,
            ', '
        ) AS reasons
    FROM test_books b
),
classified AS (
    SELECT
        DATE '2026-03-31' AS as_of_date,
        book_id,
        title,
        stock,
        category_id,
        reasons,
        CASE
            WHEN reasons IS NOT NULL THEN 'REVIEW'
            WHEN stock <= 3 THEN 'REORDER'
            ELSE 'OTHER'
        END AS bucket
    FROM checks_by_book
)
SELECT
    DATE '2026-03-31' AS as_of_date,
    c.category_id,
    CASE
        WHEN GROUPING(c.category_id) = 1 THEN 'TOTAL'
        ELSE c.category_name
    END AS category_name,
    COUNT(x.book_id) AS registered_books,
    COUNT(CASE WHEN x.bucket = 'REORDER' THEN 1 END) AS reorder_count,
    COUNT(CASE WHEN x.bucket = 'REVIEW' THEN 1 END) AS review_count,
    COUNT(CASE WHEN x.bucket = 'OTHER' THEN 1 END) AS other_count,
    CASE
        WHEN COUNT(x.book_id) = 0 THEN 0
        ELSE SUM(x.stock)
    END AS known_copies,
    COUNT(x.book_id) - COUNT(x.stock) AS unknown_books
FROM test_categories c
LEFT JOIN classified x
    ON x.category_id = c.category_id
GROUP BY GROUPING SETS ((c.category_id, c.category_name), ())
ORDER BY c.category_id ASC NULLS LAST;
