# Course 02 を表の作り直しなしで復習する

[Course 02 に戻る](../course02_sql_fundamentals/course02_README.md) · [実行前の確認](learning_guide.md)

Course 03 Lesson 02 を終えると、書籍のカテゴリ名は別の表に移ります。旧教材で CATEGORY が見つからないときも、表を削除する必要はありません。

以下の WITH は、直後の問い合わせにだけ名前付きの練習データを渡します。接続確認後に一つの枠を丸ごと選び、SQL Developer で Ctrl+Enter。次に最後の SELECT だけを教材の読み取り用 SELECT に差し替え、WITH から末尾まで再び選びます。実表を指定するスキーマ名、DDL、DML、スクリプト全体は使いません。

## Lesson 01　学習項目を選ぶ

作成日時は復習用に固定しました。期待結果は5行、先頭は SQL Basics です。

```sql
WITH learning_topics (topic_id, topic_name, status, created_at) AS (
    SELECT 1, 'SQL Basics', 'READY', DATE '2025-01-01' FROM dual
    UNION ALL
    SELECT 2, 'SELECT', 'PLANNED', DATE '2025-01-01' FROM dual
    UNION ALL
    SELECT 3, 'Filtering', 'PLANNED', DATE '2025-01-01' FROM dual
    UNION ALL
    SELECT 4, 'Sorting', 'PLANNED', DATE '2025-01-01' FROM dual
    UNION ALL
    SELECT 5, 'Joins', 'PLANNED', DATE '2025-01-01' FROM dual
)
SELECT topic_id, topic_name
FROM learning_topics
ORDER BY topic_id;
```

## Lesson 02〜06　15冊の書店

[初期の15冊](../course02_sql_fundamentals/lesson02_filtering_rows/course02_lesson02_setup.sql)と[7冊の副題](../course02_sql_fundamentals/lesson04_expressions_and_null/course02_lesson04_setup.sql)をまとめています。Lesson 02〜03 の元の表には副題がありません。6列だけを見る場合は、SELECT * の代わりに book_id, title, category, price, stock, published_year を指定します。

```sql
WITH books (book_id, title, category, price, stock, published_year, subtitle) AS (
    SELECT 1001, 'SQL Fundamentals', 'Technology', 2800, 12, 2022, 'A Practical Introduction to Relational Queries' FROM dual
    UNION ALL
    SELECT 1002, 'Advanced SQL Engineering', 'Technology', 4200, 5, 2024, 'Patterns for Reliable Database Applications' FROM dual
    UNION ALL
    SELECT 1003, 'Database Design Basics', 'Technology', 3200, 0, 2021, 'From Tables to Relationships' FROM dual
    UNION ALL
    SELECT 1004, 'Python for Data Analysis', 'Data Science', 3600, 8, 2023, 'Working with Real-World Datasets' FROM dual
    UNION ALL
    SELECT 1005, 'Practical Machine Learning', 'Data Science', 4500, 3, 2025, NULL FROM dual
    UNION ALL
    SELECT 1006, 'Statistics for Everyone', 'Data Science', 2500, 10, 2020, NULL FROM dual
    UNION ALL
    SELECT 1007, 'Business Analytics', 'Business', 3000, 6, 2022, 'Methods for Data-Driven Decisions' FROM dual
    UNION ALL
    SELECT 1008, 'The Modern Manager', 'Business', 2200, 0, 2019, NULL FROM dual
    UNION ALL
    SELECT 1009, 'World History Essentials', 'History', 1800, 7, 2018, NULL FROM dual
    UNION ALL
    SELECT 1010, 'Modern Japanese History', 'History', 2400, 4, 2021, NULL FROM dual
    UNION ALL
    SELECT 1011, 'Climate and Society', 'Environment', 2700, 9, 2024, 'Understanding Climate in a Changing World' FROM dual
    UNION ALL
    SELECT 1012, 'Sustainable Cities', 'Environment', 3100, 2, 2025, NULL FROM dual
    UNION ALL
    SELECT 1013, 'SQL Query Practice', 'Technology', 1900, 15, 2020, 'Exercises for Better SQL' FROM dual
    UNION ALL
    SELECT 1014, 'Data Visualization Basics', 'Data Science', 2900, 0, 2022, NULL FROM dual
    UNION ALL
    SELECT 1015, 'Economics in Daily Life', 'Business', 1600, 11, 2017, NULL FROM dual
)
SELECT book_id, title
FROM books
WHERE stock = 0
ORDER BY book_id;
```

期待する ID は 1003、1008、1014。次は「在庫が2冊以下」に変え、増えた1冊を特定しましょう。

副題の確認では最後の SELECT から末尾までを次に置き換えます。

```sql
SELECT COUNT(*) AS total_books, COUNT(subtitle) AS with_subtitle
FROM books;
```

期待値は15冊と7冊です。8冊との差が何を意味するか説明しましょう。この方法では後続コース用の実表は準備されません。

## Course 03 Lesson 01　表を分ける前の状態を調べる

[表を分ける理由を説明する](../course03_multiple_tables_and_relationships/lesson01_relational_database_basics/course03_lesson01.md)に戻るときも、上の15冊を使えます。同じカテゴリが何冊に繰り返し書かれているか、まず予想しましょう。

15冊の枠の最後の `SELECT book_id, title` から末尾までを、次の文に差し替えます。**実行範囲は WITH books からセミコロンまで**です。

```sql
SELECT category, COUNT(*) AS book_count
FROM books
GROUP BY category
ORDER BY category;
```

<details>
<summary>件数と考え方を確認する</summary>

Business は3冊、Data Science は4冊、Environment と History は各2冊、Technology は4冊です。合計15冊、カテゴリは5種類です。Technology を改名するなら、今の形式では4行を直す必要があります。カテゴリ表に名前を1回だけ登録すれば、何行で済むでしょうか。

</details>

同じ手順で、演習 SQL の書籍一覧とカテゴリの種類数を調べる文も試せます。WITH はその1文の中だけで有効です。USER_TAB_COLUMNS や USER_CONSTRAINTS は実表の情報を返すので、移行後の列や制約が表示されても正常です。
