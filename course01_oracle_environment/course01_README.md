# Course 01 — Oracle Environment

[全コース](../README.md) · [実行前の確認](../docs/learning_guide.md)

Oracle の構成と接続先を確認します。既存ユーザーがあれば作成手順を飛ばします。

- [01　接続先を見分ける](lesson01_oracle_database_overview/course01_lesson01.md)
- [02　学習用ユーザーを確認する](lesson02_connect_to_freepdb1/course01_lesson02.md)
- [03　実行方法を選ぶ](lesson03_sql_clients/course01_lesson03.md)
- [04　表の所有者を調べる](lesson04_users_schemas_tablespaces/course01_lesson04.md)
- [05　最初の表を検品する](lesson05_first_database_objects/course01_lesson05.md)


> Build the Oracle environment used throughout SQL-Engineering-Lab.

---

## Overview

Welcome to the first course of **SQL-Engineering-Lab**.

Before writing SQL, you need a reliable database environment.

In this course, you will prepare Oracle Database Free for the rest of the learning journey. You will learn how to connect to the database, understand Oracle's basic architecture, and create your first database objects.

This course focuses on building a solid foundation rather than covering advanced Oracle administration.

By the end of this course, you will have a fully working Oracle learning environment ready for the rest of SQL-Engineering-Lab.

---

## Learning Objectives

After completing this course, you will be able to:

- Explain the basic Oracle Database architecture
- Connect to Oracle Database Free
- Connect to the `FREEPDB1` pluggable database
- Use SQL*Plus and SQL Developer
- Understand Users, Schemas, and Tablespaces
- Create your first database objects
- Execute SQL scripts successfully

---

## Course Structure

| Lesson | Topic |
|---------|-------|
| Lesson 01 | Oracle Database Overview |
| Lesson 02 | Connect to FREEPDB1 |
| Lesson 03 | SQL Clients |
| Lesson 04 | Users, Schemas, and Tablespaces |
| Lesson 05 | Creating Your First Database Objects |

---

## Learning Flow

Complete the lessons in order.

```
Oracle Database Overview
            │
            ▼
Connect to FREEPDB1
            │
            ▼
SQL Clients
            │
            ▼
Users / Schemas / Tablespaces
            │
            ▼
First Database Objects
```

Each lesson builds on the previous one.

---

## Directory Structure

```
course01_oracle_environment/

├── course01_README.md
├── lesson01_oracle_database_overview/
├── lesson02_connect_to_freepdb1/
├── lesson03_sql_clients/
├── lesson04_users_schemas_tablespaces/
└── lesson05_first_database_objects/
```

---

## Expected Outcome

By the end of this course, your Oracle environment should include:

- Oracle Database Free
- FREEPDB1
- SQL*Plus
- SQL Developer
- A learning user
- A learning schema
- A sample table
- Sample data

This environment will be used throughout the remaining courses.

---

## Next Course

After completing this course, continue to:

**Course 2 — SQL Fundamentals**

You will begin learning SQL using the environment prepared in this course.