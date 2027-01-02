# Course 07 · Lesson 01 — BOOK-001 在庫未確認書籍の調査

[自分用の作業シート](../../docs/practice_sheet.md) · [実行前の確認](../../docs/learning_guide.md)


[Course 07 一覧](../course07_README.md) → [BOOK-002](../lesson02_reorder_priority/course07_lesson02.md)

**この Lesson でできるようになること**　曖昧な依頼から一覧の条件を決め、0冊と未確認を区別し、仕様変更の影響を具体的な書籍IDで説明できます。

**前提知識**　表の行と列が読めれば始められます。[SELECT](../../course02_sql_fundamentals/lesson01_select_basics/course02_lesson01.md)、[絞り込み](../../course02_sql_fundamentals/lesson02_filtering_rows/course02_lesson02.md)、[並べ替え](../../course02_sql_fundamentals/lesson03_sorting_results/course02_lesson03.md)と[NULL](../../course02_sql_fundamentals/lesson04_expressions_and_null/course02_lesson04.md) を復習できます。

## 1. 依頼票を読み、要件を確認する

> **店舗管理担当から開発担当へ**
> 前回の発注で保留になった本があります。次の発注までに、棚卸し担当が棚を確認する本の一覧をください。どの本か分かるようにお願いします。

| book_id | title | stock |
|---:|---|---:|
| 101 | Maps | 3 |
| 102 | Rivers | 2 |
| 103 | Stars | 0 |
| 104 | Clouds | NULL |
| 105 | Forests | 4 |
| 106 | Islands | 2 |

103と104のどちらに人を送りますか。判断に必要な質問と、一覧を使いやすくする質問を考えましょう。担当者に聞きたいことを二つ書いてから回答を開いてください。

<details>
<summary>担当者の回答を確認する</summary>

0冊は数え終わった結果なので、再確認は不要です。在庫数が未入力の本だけをお願いします。書籍ID、書名、在庫数の順で、1種類につき1行、IDの小さい順にしてください。未入力の値はそのまま残してください。該当なしなら0行で構いません。登録や発注は不要です。

</details>

一覧の1行が何を表すかを自分の言葉で書き、基本例（01-A）の列名と結果を紙に書き出してください。

## 2. 初版（V1）を組み立てる

書籍IDは book_id、書名は title、在庫は stock です。0冊は数え終えた結果、NULL は未入力です。最後の FROM と ORDER BY の間に、対象を絞る WHERE を加えます。

**入力を確認するSQL**　下の例を自分の作業欄に写します。WITH はこの一文の中だけで使う表に名前を付けます。DUAL から架空の1行を作り、UNION ALL でつなぎます。CAST は未入力の値の型を指定します。必要な定義を残して最後の SELECT を書き換え、WITH から末尾までを一文として扱います。

紙上で進められます。実機で試すのは承認後に限ります。[安全ガイド](../../docs/database_safety.md)に従い、ログインユーザーと現在のスキーマが SQL_LAB、接続先が FREEPDB1 であることを確認します。実表の操作や後片付けは不要です。接続先の違い、エラー、想定外の結果があれば作業を止めて確認します。

```sql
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
ORDER BY book_id ASC;
```

<details>
<summary>ヒント1　入力のどこを見るか</summary>

書名の列を隠しても、確認する本は決められますか。

</details>

<details>
<summary>ヒント2　SQLでどう表すか</summary>

`stock = NULL` の比較結果は不明（UNKNOWN）です。WHERE が残すのは真（TRUE）の行だけです。未入力かどうかは「列名 IS NULL」で調べます。

</details>

## 3. 初版を検証する

毎回Aの入力に戻し、表で指定した架空の値だけを変更します。NULL は引用符で囲みません。

| ケース | 基本例からの変更 | 確認する点 |
|---|---|---|
| 01-A | 元の6件 | 0冊と未確認を区別できるか |
| 01-B | 101の Maps を `CAST(NULL AS VARCHAR2(100))` にする | 書名だけ空欄の場合 |
| 01-C | 104の Clouds を同じ式で未入力にする | 両方が空欄でも1行か |
| 01-D | 104の在庫を0にする | 全件確認済みの場合 |
| 01-E | 106の在庫も `CAST(NULL AS NUMBER)` にし、UNION ALL を行間に残して6行を逆順にする | 入力順に依存しないか |

**テスト記録**　初版と修正版で1枚ずつ用意します。先に予想を書き、列の値、件数、順序、重複を照合します。該当なしは「0件」、未実行は「未実施」と書き分けます。差があれば直す前に原因を記録してください。

| ケース | 自分の予想 | 期待値 | 紙上確認 | Oracle実測 | 差異・原因 | 判定 |
|---|---|---|---|---|---|---|
| 01-A | — | — | — | 未実施 | — | 保留 |
| 01-B | — | — | — | 未実施 | — | 保留 |
| 01-C | — | — | — | 未実施 | — | 保留 |
| 01-D | — | — | — | 未実施 | — | 保留 |
| 01-E | — | — | — | 未実施 | — | 保留 |

<details>
<summary>予想を書いたら開く　初版の期待結果</summary>

（ID、書名、在庫）の順に表示します。

| ケース | 初版の期待結果（表示順） |
|---|---|
| 01-A | (104, Clouds, NULL) |
| 01-B | (104, Clouds, NULL) |
| 01-C | (104, NULL, NULL) |
| 01-D | 0件 |
| 01-E | (104, Clouds, NULL) → (106, Islands, NULL) |

103は0冊と確認済みです。B の101は書名がなくても在庫は確認済みです。D は全件の在庫が分かっているため、0件が正しい結果です。

</details>

## 4. 仕様変更に対応する

<details>
<summary>初版と記録を残してから追加依頼を開く</summary>

> 書名が未入力の本も同じ一覧に入れてください。在庫数と書名が両方とも未入力なら、棚卸し担当が二度調べずに済むように1行にしてください。IDがあれば本を特定できます。

初版を残して修正版（V2）を作ります。変える条件と維持する条件を一つずつ書き、同じ入力で全ケースを再確認してください。変更しない部分が引き続き正しく動くかを調べることを**回帰テスト**と呼びます。

</details>

<details>
<summary>ヒント3　変更の影響を考える</summary>

IDごとに在庫と書名の未入力に印を付けます。片方だけに印があるとき、AND と OR のどちらなら拾えるでしょうか。

</details>

<details>
<summary>修正版を作ったら開く　両版の比較と解答SQL</summary>

（ID、書名、在庫）の順に表示します。

| ケース | 期待する行（表示順） | 理由 |
|---|---|---|
| 01-A | (104, Clouds, NULL) | 書名は全件入力済み |
| 01-B | (101, NULL, 3) → (104, Clouds, NULL) | 片方が未入力なら対象。101の3冊はそのまま表示 |
| 01-C | (104, NULL, NULL) | 理由が二つでも訪問は1回 |
| 01-D | 0件 | 全項目が入力済み |
| 01-E | (104, Clouds, NULL) → (106, Islands, NULL) | 小さいIDが先 |

[解答SQLを開く](course07_lesson01.sql)　基本例のSQLを1文ずつ自分のものと比べましょう。初版は在庫だけを調べ、修正版は OR でどちらかの未入力を拾います。1行につき一度判定するため、両方に一致しても1行です。二つの抽出結果を UNION ALL で足すと、C の104が重複します。

</details>

## 5. 同僚のSQLをレビューする

同僚の修正版は `WHERE stock IS NULL AND title IS NULL` です。「C が通ったので提出できますか」と聞かれました。どのケースでどの本が消えますか。該当ケース、業務への影響、修正案を伝えましょう。

<details>
<summary>レビューコメント例</summary>

「01-Bでは101は書名だけ、104は在庫だけが未入力です。AND だと両方とも一覧から消えます。どちらか一方で対象になるよう OR に直し、01-Cで104が1行だけになることも確認してください。」

</details>

**発展課題**　103の在庫は0のまま、書名だけを未入力にしたら、どちらの版で対象になりますか。

## 6. 担当者への完了報告を書く

両版のSQLとテスト記録、レビューコメントをそろえます。[評価基準](../../docs/practical_learning_method.md)を読み、担当者が次に取る行動を判断できる報告を書きましょう。

> 担当者様。今回の対象は［範囲］です。変更前後で［差分と理由］。紙上確認［結果］、実機確認［結果または未実施］、残件［次の対応］です。

<details>
<summary>自分の報告を書いたら開く　紙上確認までの報告例</summary>

棚卸し担当者様。在庫数か書名が未入力の本を、書籍ID順にお渡しする想定です。基本例では104の在庫をご確認ください。103は0冊と確認済みです。書名だけが空欄の例では101も加わります。両方が空欄の104は1行です。架空の5ケースで両版の結果を紙上照合しました。実機確認は未実施です。承認後に表示内容と順序を確認します。

</details>

レビュー資料　[案件の詳細設計](../../docs/course07_detailed_design.md)・[テストデータ設計](../../docs/course07_test_data.md)

---

[← Course 06](../../course06_database_design_and_schema_objects/lesson06_indexes_and_schema_design/course06_lesson06.md) · [Course 07 一覧](../course07_README.md) · [次の課題 →](../lesson02_reorder_priority/course07_lesson02.md)
