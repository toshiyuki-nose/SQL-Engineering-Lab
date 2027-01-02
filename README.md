# SQL-Engineering-Lab

> **Learn SQL. Design Databases. Engineer Better Queries.**

A hands-on SQL and database engineering learning project built around **Oracle Database 23ai Free**.

---

## はじめての方へ

[最初の5分とコース別の再開手順](docs/learning_guide.md) · [表を変えずに復習](docs/course02_replay.md) · [案件の作業シート](docs/practice_sheet.md)

Course 01〜06 は日本語の問いと英語の解説、Course 07 は日本語の業務案件です。まず結果を予想し、実行後に違いの理由を説明してから次へ進みます。

> 「明日は書店の発注日です。在庫が少ない本を、急ぎの順に一覧にしてもらえますか？」

最初の仕事は、発注担当者に質問を返すことです。「少ない」とは何冊でしょう。まだ棚を確認していない本は、在庫ゼロと同じ扱いでよいでしょうか。

**[最初の案件に取り組む — 書店の発注リスト](docs/development_workflow.md)**

架空の6冊を使います。Oracle や Git の準備ができていなくても、紙とペンで始められます。まず一覧に載る本を予想し、次に SQL を書き、発注条件が変わったら修正します。最後に、どの本が増えたのかを担当者に伝えます。

| やりたいこと | 入口 |
|---|---|
| SQL を初めて読む | [列を選ぶ](course02_sql_fundamentals/lesson01_select_basics/course02_lesson01.md) → [行を絞る](course02_sql_fundamentals/lesson02_filtering_rows/course02_lesson02.md) → [並べ替える](course02_sql_fundamentals/lesson03_sorting_results/course02_lesson03.md) |
| 書店の依頼から実装・検証・報告まで体験する | [Course 07 の6案件](course07_practical_sql_foundations/course07_README.md) → [在庫未確認書籍の調査](course07_practical_sql_foundations/lesson01_unverified_stock/course07_lesson01.md) |
| 自分の SQL と解答例を比較する | [演習シート](templates/lesson.md)のヒントと解答を必要なところだけ開く |
| Oracle で試す準備をする | [安全ガイド](docs/database_safety.md)を読み、[Course 01](course01_oracle_environment/course01_README.md)で環境を確認する |
| 教材を改善する | [変更の進め方とレビュー基準](CONTRIBUTING.md)を確認する |

Course 01〜06 の本編は英語です。Course 07 では、書店からの依頼、SQL の組み立て方、テスト、レビュー、報告を日本語で学べます。最初に期待する結果を書き、必要なときだけヒントや解答を開いてください。

## Overview

Practice Oracle SQL by taking a request from a bookstore buyer, predicting the result, writing a query and testing a change. Start with the [six-book exercise](templates/lesson.md) on paper. Use the [SQL worksheet](templates/lesson.sql) for your own attempts. The worksheet contains comments only.

The courses below build from the first SELECT to relational design and schema objects. Read each lesson's prerequisites before running its scripts. Some lessons change data or create objects.

---

## Learning Progress

**Courses 01–07 · 41 lessons in total.**

| Course | Subject | Lessons | Status |
|---|---|---:|---|
| [01](course01_oracle_environment/course01_README.md) | Oracle Environment | 5 | Complete |
| [02](course02_sql_fundamentals/course02_README.md) | SQL Fundamentals | 6 | Complete |
| [03](course03_multiple_tables_and_relationships/course03_README.md) | Multiple Tables and Relationships | 6 | Complete |
| [04](course04_data_manipulation_and_transactions/course04_README.md) | Data Manipulation and Transactions | 6 | Complete |
| [05](course05_advanced_sql_queries/course05_README.md) | Advanced SQL Queries | 6 | Complete |
| [06](course06_database_design_and_schema_objects/course06_README.md) | Database Design and Schema Objects | 6 | Complete |
| [07](course07_practical_sql_foundations/course07_README.md) | Practical SQL Foundations | 6 | SQL verified on Oracle |
| **Total** | | **41** | |

The curriculum will continue to grow as new courses are designed and reviewed.

---

## Curriculum

### Course 01 — Oracle Environment

Establish an Oracle learning environment and understand its core components.

- Oracle Database overview
- Connecting to FREEPDB1
- SQL clients
- Users, schemas, and tablespaces
- First database objects

[Explore Course 01](course01_oracle_environment/course01_README.md)

### Course 02 — SQL Fundamentals

Build a foundation in querying and analyzing relational data.

- SELECT basics
- Filtering rows
- Sorting results
- Expressions and NULL
- SQL functions
- Aggregation and grouping

[Explore Course 02](course02_sql_fundamentals/course02_README.md)

### Course 03 — Multiple Tables and Relationships

Understand relationships and retrieve information across tables.

- Relational database basics
- Creating related tables
- INNER JOIN
- OUTER JOIN
- Multiple-table joins
- Subqueries

[Explore Course 03](course03_multiple_tables_and_relationships/course03_README.md)

### Course 04 — Data Manipulation and Transactions

Learn how to modify data while protecting consistency and integrity.

- INSERT statements
- UPDATE statements
- DELETE statements
- MERGE and upsert
- Transactions, COMMIT, and ROLLBACK
- Data integrity and safe DML practices

[Explore Course 04](course04_data_manipulation_and_transactions/course04_README.md)

### Course 05 — Advanced SQL Queries

Develop more expressive, maintainable SQL queries.

- CASE expressions
- Common Table Expressions (CTEs)
- Set operations
- Window function basics
- Advanced window functions
- Query refactoring

[Explore Course 05](course05_advanced_sql_queries/course05_README.md)

### Course 06 — Database Design and Schema Objects

Design reliable relational structures and build reusable Oracle schema objects.

- Relational database design and ER modeling
- Database normalization (1NF, 2NF, 3NF)
- Constraints and data integrity
- Views
- Sequences and identity columns
- Indexes and schema design

[Explore Course 06](course06_database_design_and_schema_objects/course06_README.md)

### Course 07 — Practical SQL Foundations

Work through six bookstore requests in Japanese. Start with a missing stock count and finish by reconciling a monthly inventory report. Each lesson includes a change request, tests, a code review and a handoff. The reference queries use fictional rows from DUAL.

[Explore Course 07](course07_practical_sql_foundations/course07_README.md)

---

## Learning Environment

| Component | Configuration |
|---|---|
| Database | Oracle Database 23ai Free |
| Container Database | FREE |
| Pluggable Database | FREEPDB1 |
| Learning Schema | SQL_LAB |
| Command-line Client | SQL*Plus |
| GUI Client | Oracle SQL Developer |

The **SQL_LAB** schema contains the Book Store Database used in the exercises, alongside additional learning tables.

The Book Store Database includes four related tables:

- **CATEGORIES** — book categories
- **BOOKS** — book records
- **AUTHORS** — author records
- **BOOK_AUTHORS** — relationships between books and authors

For the documented schema inventory, tables, constraints, indexes, and environment checks, see [Oracle Environment](docs/oracle_environment.md).

---

## Repository Structure

The main directories cover the curriculum, practice materials and repository checks.

```text
SQL-Engineering-Lab/
├── README.md
├── CONTRIBUTING.md
├── AGENTS.md
├── .gitattributes
├── .github/workflows/validate.yml
├── course01_oracle_environment/
├── course02_sql_fundamentals/
├── course03_multiple_tables_and_relationships/
├── course04_data_manipulation_and_transactions/
├── course05_advanced_sql_queries/
├── course06_database_design_and_schema_objects/
├── course07_practical_sql_foundations/
├── docs/
│   ├── course02_replay.md
│   ├── course07_detailed_design.md
│   ├── course07_test_data.md
│   ├── database_safety.md
│   ├── development_workflow.md
│   ├── learning_guide.md
│   ├── oracle_environment.md
│   ├── phase3_curriculum.md
│   ├── practical_learning_method.md
│   ├── practice_sheet.md
│   └── sql_standards.md
├── scripts/course07_environment_check.sql
├── scripts/validate_repository.ps1
└── templates/
```

Each course contains lesson documentation and supporting SQL exercises. Files follow a consistent naming convention:

| File type | Naming convention |
|---|---|
| Lesson documentation | `courseNN_lessonNN.md` |
| Main SQL exercise | `courseNN_lessonNN.sql` |
| Setup script | `courseNN_lessonNN_setup.sql` |
| Cleanup script | `courseNN_lessonNN_cleanup.sql` |
| Role-specific SQL script | `courseNN_lessonNN_sys.sql` or `courseNN_lessonNN_user.sql` |

`NN` represents the two-digit course or lesson number. Supporting scripts are included only where needed.

---

## Learning Workflow

1. Ask the requester what one output row means and how to treat missing values.
2. Predict the result from a small sample. Write your first query before opening the answer.
3. Check the IDs, values and order. Record any difference between expected and observed results.
4. Keep version 1. Change one rule, then test the rules that should still hold.
5. Explain the change to the requester and give a reviewer evidence for your decision.

For database work, follow the [safety guide](docs/database_safety.md). For lesson changes, use the [SQL standards](docs/sql_standards.md) and [contribution guide](CONTRIBUTING.md). The repository validator checks files and links. It does not run the queries.

---

## Future Roadmap

Potential future topics include:

- Execution plans and AUTOTRACE
- Oracle Optimizer and optimizer statistics
- SQL performance tuning
- PL/SQL, procedures, functions, packages, and triggers
- Materialized views and partitioning
- Database security and operations
- An end-to-end database engineering project

See the [Phase 3 curriculum](docs/phase3_curriculum.md) for planned work in Courses 08–15.

---

## References

This repository draws inspiration from SQL learning resources and Oracle documentation. Its lesson materials, examples, exercises, and engineering notes are developed for the Oracle learning environment.

Recommended references:

- *Learn SQL in 24 Hours: The Complete Beginner's Guide*
- *SQL実践入門*
- [Oracle Database Documentation](https://docs.oracle.com/en/database/)

---

## Project Principle

**Learn by executing. Verify what happens. Understand why it works.**
