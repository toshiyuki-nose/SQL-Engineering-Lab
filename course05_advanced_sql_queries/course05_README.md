# Course 05 — Advanced SQL Queries

[全コース](../README.md) · [実行前の確認](../docs/learning_guide.md)

Course 03 の結合と Course 02 の集計を先に確認します。

- [01　条件で分類する](lesson01_case_expressions/course05_lesson01.md)
- [02　処理を段階に分ける](lesson02_common_table_expressions/course05_lesson02.md)
- [03　重複の扱いを選ぶ](lesson03_set_operations/course05_lesson03.md)
- [04　同順位を扱う](lesson04_window_functions_basics/course05_lesson04.md)
- [05　前の行と比べる](lesson05_advanced_window_functions/course05_lesson05.md)
- [06　書き換えの結果を検証する](lesson06_query_refactoring/course05_lesson06.md)


## Overview

Build on the Book Store Database developed in Courses 01–04. This course focuses on writing expressive, maintainable, read-only analytical queries in Oracle Database Free.

## Prerequisites

- Courses 01–04 completed.
- Connect to the `SQL_LAB` schema in PDB `FREEPDB1`.
- Tables: `BOOKS`, `CATEGORIES`, `AUTHORS`, `BOOK_AUTHORS`.
- Execute scripts from the repository root using SQL*Plus.

## Curriculum

| Lesson | Title | Topics |
| --- | --- | --- |
| 01 | CASE Expressions | Searched/simple CASE, NULL handling, classification, conditional aggregation |
| 02 | Common Table Expressions | WITH clause, readable multi-stage queries |
| 03 | Set Operations | UNION, UNION ALL, INTERSECT, MINUS |
| 04 | Window Functions Basics | OVER, PARTITION BY, ROW_NUMBER, RANK |
| 05 | Advanced Window Functions | LAG, LEAD, running totals, moving aggregates |
| 06 | Query Refactoring | Readability, correctness, maintainability, comparisons |

## Working Method

1. Read each lesson's `courseNN_lessonNN.md`.
2. Execute `courseNN_lessonNN.sql` in SQL*Plus.
3. Review the generated `logs/lessonNN.log` file.
4. Verify results and answer the practice questions.
5. Review the lesson before committing changes to GitHub.

Execution logs are intentionally excluded from Git tracking.

## Database Safety

Course 05 exercises are designed as read-only SELECT queries. Avoid modifying the shared Book Store Database while running these lessons.

## References

- *Learn SQL in 24 Hours: The Complete Beginner's Guide* — Aniket Jain
- *SQL実践入門*
- Oracle Database SQL Language Reference

All explanations and exercises are independently written for this repository.
