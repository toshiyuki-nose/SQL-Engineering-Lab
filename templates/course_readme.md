# Course {{COURSE}} — {{TOPIC}}

## Your role

You are a junior developer supporting a bookstore. The purchasing team needs a reliable list of books to reorder. A missed book can leave a shelf empty. An extra row can trigger an unnecessary purchase.

## What you will deliver

A first query, a revised query, a test record and a short note for the reviewer. By the end, you should be able to explain why each book appears or is missing.

## Before you start

- Know how to read a table and select named columns. A row represents one book, identified by its book ID.
- Start with the sample rows in the lesson. No database is needed for planning or checking expected results.
- For approved practice only, use Oracle Database 23ai Free, SQL_LAB in FREEPDB1. Verify the user, current schema and PDB before running a query. Stop on a mismatch.
- Read the repository's docs/database_safety.md and docs/sql_standards.md. Use synthetic data only.

## Work queue

| Lesson | Request | Skill | Evidence for review |
|---|---|---|---|
| {{LESSON}} | Prepare a reorder list | Filter rows and sort ties | Expected IDs, two query versions and a boundary test |

## How to work

Read the lesson before opening the SQL worksheet. Ask a question, predict the output, write your query, then compare it with the acceptance checks. Keep the first version when the buyer changes the rule.

## Ready for review

- [ ] I can explain the request without using SQL terms.
- [ ] I can explain one included row and one excluded row.
- [ ] I tested the changed rule and checked that the other rules still hold.
- [ ] My handoff distinguishes predictions from observed results and names any remaining uncertainty.
