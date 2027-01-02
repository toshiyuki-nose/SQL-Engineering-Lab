# Course 07 · Lesson 04 — BOOK-004 カテゴリ別在庫の集計

[自分用の作業シート](../../docs/practice_sheet.md) · [実行前の確認](../../docs/learning_guide.md)


[BOOK-003](../lesson03_book_search/course07_lesson03.md) ← [Course 07 一覧](../course07_README.md) → [BOOK-005](../lesson05_missing_author_links/course07_lesson05.md)

**この Lesson でできるようになること**　登録件数、確認済み冊数、未確認件数を分け、空の売場と未確認の売場を説明できます。

**前提知識**　[Course 03](../../course03_multiple_tables_and_relationships/course03_README.md) の結合と副問い合わせ。

## 1. 依頼票を読み、要件を確認する

> 店長です。棚卸しがどこまで進んだか売場ごとに知りたいです。本の種類、数えた冊数、まだ確認が必要な種類をまとめてください。

| ID | 書名 | 副題 | 在庫 | カテゴリ | 著者ID |
|---|---|---|---:|---|---|
| 101 | Maps | River Guide | 3 | 10 地理 | 1, 2 |
| 102 | Rivers | River Atlas | 2 | 10 地理 | 1 |
| 103 | Stars | Rivers | 0 | 20 自然 | 2 |
| 104 | Clouds | NULL | NULL | 30 気象 | 3 |
| 105 | Forests | NULL | 4 | 20 自然 | なし |
| 106 | Islands | Hidden Rivers | 2 | 10 地理 | 3 |

カテゴリ40（歴史）には書籍がありません。1件は書籍ID一つ、1冊は本の実物一つを表します。

売場ごとに枠を描き、書籍IDと冊数を書きます。空の枠と、全件の在庫が不明な枠の表示を店長に確認しましょう。担当者に聞きたいことを二つ書いてから回答を開いてください。

<details>
<summary>担当者の回答を確認する</summary>

まず書籍のある売場だけを表示します。カテゴリID・名前・登録件数・確認済み冊数・未確認件数の順で、1売場1行、ID昇順です。全件未確認の合計はNULL、一部だけ確認済みならその分だけ合計します。

</details>

一覧の1行が何を表すかを自分の言葉で書き、基本例（04-A）の列名と結果を紙に書き出してください。

## 2. 初版（V1）を組み立てる

test_categories と test_books を category_id で結びます。INNER JOIN は両方に対応がある行を返します。同じ売場の明細を囲み、GROUP BY でカテゴリIDと名前ごとに1行にまとめましょう。

**入力を確認するSQL**　下の例を自分の作業欄に写します。WITH はこの一文の中だけで使う表に名前を付けます。DUAL から架空の1行を作り、UNION ALL でつなぎます。CAST は未入力の値の型を指定します。必要な定義を残して最後の SELECT を書き換え、WITH から末尾までを一文として扱います。

紙上で進められます。実機で試すのは承認後に限ります。[安全ガイド](../../docs/database_safety.md)に従い、ログインユーザーと現在のスキーマが SQL_LAB、接続先が FREEPDB1 であることを確認します。実表の操作や後片付けは不要です。接続先の違い、エラー、想定外の結果があれば作業を止めて確認します。

```sql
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
SELECT c.category_id, c.category_name, b.book_id, b.stock
FROM test_categories c
INNER JOIN test_books b
    ON b.category_id = c.category_id
ORDER BY c.category_id, b.book_id;
```

<details>
<summary>ヒント1　入力のどこを見るか</summary>

地理の在庫は3、2、2冊です。種類を数える列と冊数を足す列はどれですか。COUNT(列名) は値が入っている行だけを数えます。

</details>

<details>
<summary>ヒント2　SQLでどう表すか</summary>

登録件数から COUNT(b.stock) を引くと未確認件数になります。0冊は確認済みです。SUM は未入力を飛ばしますが、数値が一つもなければ結果は NULL です。

</details>

## 3. 初版を検証する

毎回Aの入力に戻し、表で指定した架空の値だけを変更します。NULL は引用符で囲みません。D は test_books 内の各 FROM dual の直後だけに `WHERE 1 = 0` を加えます。常に偽なので書籍だけが0件になり、売場は残ります。

| ケース | 観点 | 基本入力からの変更 |
|---|---|---|
| 04-A | 正常・欠損 | 基本 |
| 04-B | 境界 | 104 の在庫を0 |
| 04-C | 一部欠損 | 102 の在庫を NULL |
| 04-D | 空入力 | 書籍だけ0件 |

**テスト記録**　初版と修正版で1枚ずつ用意します。先に予想を書き、列の値、件数、順序、重複を照合します。該当なしは「0件」、未実行は「未実施」と書き分けます。差があれば直す前に原因を記録してください。

| ケース | 自分の予想 | 期待値 | 紙上確認 | Oracle実測 | 差異・原因 | 判定 |
|---|---|---|---|---|---|---|
| 04-A | — | — | — | 未実施 | — | 保留 |
| 04-B | — | — | — | 未実施 | — | 保留 |
| 04-C | — | — | — | 未実施 | — | 保留 |
| 04-D | — | — | — | 未実施 | — | 保留 |

<details>
<summary>予想を書いたら開く　初版の期待結果</summary>

各組は（登録件数、確認済み冊数、未確認件数）です。左からカテゴリ10、20、30、40の順で、初版では空の売場を省きます。

| ケース | 初版 |
|---|---|
| 04-A | (3,7,0) (2,4,0) (1,NULL,1) |
| 04-B | (3,7,0) (2,4,0) (1,0,0) |
| 04-C | (3,5,1) (2,4,0) (1,NULL,1) |
| 04-D | 0件 |

</details>

## 4. 仕様変更に対応する

<details>
<summary>初版と記録を残してから追加依頼を開く</summary>

> まだ本を置いていない売場も含めてください。その売場では3つの数をすべて0にしてください。

初版を残して修正版（V2）を作ります。変える条件と維持する条件を一つずつ書き、同じ入力で全ケースを再確認してください。変更しない部分が引き続き正しく動くかを調べることを**回帰テスト**と呼びます。

</details>

<details>
<summary>ヒント3　変更の影響を考える</summary>

LEFT JOIN は左表の行をすべて残します。書籍がないとき、右表の book_id に入る値を考えてください。

</details>

<details>
<summary>修正版を作ったら開く　両版の比較と解答SQL</summary>

各組は（登録件数、確認済み冊数、未確認件数）です。左からカテゴリ10、20、30、40の順で、初版では空の売場を省きます。

| ケース | 初版 | 修正版 |
|---|---|---|
| 04-A | (3,7,0) (2,4,0) (1,NULL,1) | (3,7,0) (2,4,0) (1,NULL,1) (0,0,0) |
| 04-B | (3,7,0) (2,4,0) (1,0,0) | (3,7,0) (2,4,0) (1,0,0) (0,0,0) |
| 04-C | (3,5,1) (2,4,0) (1,NULL,1) | (3,5,1) (2,4,0) (1,NULL,1) (0,0,0) |
| 04-D | 0件 | (0,0,0) (0,0,0) (0,0,0) (0,0,0) |

A の合計は登録6件、確認済み11冊、未確認1件。30 は未確認のため合計不明。40 には本がない。外部結合後に行数を数えると空の売場を1件と誤るので、書籍IDを数える。

[解答SQLを開く](course07_lesson04.sql)　基本例のSQLを1文ずつ自分のものと比べましょう。売場を左側に置きます。COUNT(b.book_id) が0なら確認済み冊数も0、それ以外なら SUM(b.stock) を返します。これで全件未確認の売場の NULL を残せます。

</details>

## 5. 同僚のSQLをレビューする

「登録件数は COUNT(*)、合計の NULL は全部0でよい」という提案です。30と40で結合直後の行を描き、誤る指標を示してください。該当ケース、業務への影響、修正案を伝えましょう。

<details>
<summary>レビューコメント例</summary>

40には結合後の空行が1行残るため、COUNT(*) では登録1件になります。30は本が1件あり、確認済み冊数は不明です。書籍IDの件数が0のときだけ合計を0とします。C は地理の合計が3＋2＝5冊です。

</details>

**発展課題**　自然の2種類をどちらも0冊にしたとき、気象・歴史とは3指標のどこが違うでしょうか。

## 6. 担当者への完了報告を書く

両版のSQLとテスト記録、レビューコメントをそろえます。[評価基準](../../docs/practical_learning_method.md)を読み、担当者が次に取る行動を判断できる報告を書きましょう。

> 担当者様。今回の対象は［範囲］です。変更前後で［差分と理由］。紙上確認［結果］、実機確認［結果または未実施］、残件［次の対応］です。

<details>
<summary>自分の報告を書いたら開く　紙上確認までの報告例</summary>

店長様。基本例では6種類のうち1種類が未確認で、11冊まで確認できました。気象は調査中、歴史は未登録です。11冊は全在庫の確定値ではありません。以上は架空データからの予想です。実機確認は未実施です。

</details>

レビュー資料　[案件の詳細設計](../../docs/course07_detailed_design.md)・[テストデータ設計](../../docs/course07_test_data.md)

---

[← 前の課題](../lesson03_book_search/course07_lesson03.md) · [Course 07 一覧](../course07_README.md) · [次の課題 →](../lesson05_missing_author_links/course07_lesson05.md)
