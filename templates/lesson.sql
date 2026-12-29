-- Course {{COURSE}} / Lesson {{LESSON}} / {{TOPIC}}
-- Request: identify books to reorder. Read-only worksheet, not a runnable script.
-- Oracle 23ai Free. Approved practice only: SQL_LAB / SQL_LAB / FREEPDB1
-- (login / current schema / PDB). Stop on mismatch or unexpected errors.
-- No setup, persistent objects, transaction commands or cleanup required.
-- Repeating the same input should give the same ordered result.
-- Do not paste credentials or real customer data here.

-- Input for each attempt. Copy only the WITH block without the leading "-- ".
-- WITH names these six fictional rows for the single SELECT that follows.
-- UNION ALL keeps every sample row. No semicolon until your SELECT ends.
-- WITH sample_books (book_id, title, stock) AS (
--     SELECT 101, 'Maps',    3    FROM dual UNION ALL
--     SELECT 102, 'Rivers',  2    FROM dual UNION ALL
--     SELECT 103, 'Stars',   0    FROM dual UNION ALL
--     SELECT 104, 'Clouds',  NULL FROM dual UNION ALL
--     SELECT 105, 'Forests', 4    FROM dual UNION ALL
--     SELECT 106, 'Islands', 2    FROM dual
-- )

-- 1. Original request
-- My interpretation of "low":
-- Expected IDs in order:
-- Place a copy of the WITH block and your SELECT here.
-- Observed result / not run:
-- Difference and likely cause:

-- 2. Change request
-- Rule that changed:
-- Rules that must still hold:
-- Place a fresh copy of the WITH block and your revised SELECT here.
-- Expected vs observed IDs / not run:

-- 3. Regression test
-- Repeat version 2 with only the stock value for 103 changed to NULL
-- inside the fictional input. Do not issue an UPDATE.
-- Prediction / observation / reason:
-- Review note: explain the boundary, the unknown counts and the tie.
