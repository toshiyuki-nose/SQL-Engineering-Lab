# Course 07 · Lesson 05 — BOOK-005 著者との関連がない書籍の調査

[自分用の作業シート](../../docs/practice_sheet.md) · [実行前の確認](../../docs/learning_guide.md)


[BOOK-004](../lesson04_category_inventory/course07_lesson04.md) ← [Course 07 一覧](../course07_README.md) → [BOOK-006](../lesson06_monthly_stocktake/course07_lesson06.md)

**この Lesson でできるようになること**　関連の有無を2通りのSQLで確認し、書籍と著者のどちらを起点に調べるか判断できます。

**前提知識**　[Course 03](../../course03_multiple_tables_and_relationships/course03_README.md) の結合と副問い合わせ。

## 1. 依頼票を読み、要件を確認する

> 書誌担当です。著者名検索で一部の本が出ません。著者とのひも付けがない本を調べてください。共著の本は正常です。

| ID | 書名 | 副題 | 在庫 | カテゴリ | 著者ID |
|---|---|---|---:|---|---|
| 101 | Maps | River Guide | 3 | 10 地理 | 1, 2 |
| 102 | Rivers | River Atlas | 2 | 10 地理 | 1 |
| 103 | Stars | Rivers | 0 | 20 自然 | 2 |
| 104 | Clouds | NULL | NULL | 30 気象 | 3 |
| 105 | Forests | NULL | 4 | 20 自然 | なし |
| 106 | Islands | Hidden Rivers | 2 | 10 地理 | 3 |

著者は1 Aki、2 Ren、3 Sora、4 Yui です。

書籍IDと著者IDの組ごとに線を引きます。線が1本残っていればよいのか、同じ名前は合算するのかを確認しましょう。担当者に聞きたいことを二つ書いてから回答を開いてください。

<details>
<summary>担当者の回答を確認する</summary>

関連表に組が一つもない本が対象です。書籍IDと書名をID昇順でください。同名でもID別に扱います。画面障害や関連先の破損は別調査です。

</details>

一覧の1行が何を表すかを自分の言葉で書き、基本例（05-A）の列名と結果を紙に書き出してください。

## 2. 初版（V1）を組み立てる

test_book_authors は書籍と著者の組を1行ずつ持つ関連表です。全書籍を左側に置いた LEFT JOIN で著者が見つからない行を探します。次に NOT EXISTS を使った別のSQLを作り、ID、順序、重複を比べます。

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
SELECT b.book_id, b.title, ba.author_id
FROM test_books b
LEFT JOIN test_book_authors ba
    ON ba.book_id = b.book_id
ORDER BY b.book_id, ba.author_id;
```

<details>
<summary>ヒント1　入力のどこを見るか</summary>

左外部結合では関連がなければ右側の列が NULL になります。左の b.book_id と右の ba.book_id のどちらを調べますか。

</details>

<details>
<summary>ヒント2　SQLでどう表すか</summary>

NOT EXISTS は括弧内の問い合わせが0行なら真になります。内側の ba.book_id と外側の b.book_id を結びます。これを忘れると、ほかの本の関連が1件あるだけで全書籍が対象外になります。

</details>

## 3. 初版を検証する

毎回Aの入力に戻し、表で指定した架空の値だけを変更します。NULL は引用符で囲みません。B の関連は test_book_authors の閉じ括弧の直前に加えます。D はこの関連表内の各 FROM dual にだけ `WHERE 1 = 0` を付けます。

| ケース | 観点 | 基本入力からの変更 |
|---|---|---|
| 05-A | 正常・欠損 | 基本 |
| 05-B | 境界 | 関連の末尾に UNION ALL SELECT 105, 4 FROM dual を追加 |
| 05-C | 共著 | 関連の先頭行 (101,1) と直後の UNION ALL を除く |
| 05-D | 異常 | 関連だけ0件 |

**テスト記録**　初版と修正版で1枚ずつ用意します。先に予想を書き、列の値、件数、順序、重複を照合します。該当なしは「0件」、未実行は「未実施」と書き分けます。差があれば直す前に原因を記録してください。

| ケース | 自分の予想 | 期待値 | 紙上確認 | Oracle実測 | 差異・原因 | 判定 |
|---|---|---|---|---|---|---|
| 05-A | — | — | — | 未実施 | — | 保留 |
| 05-B | — | — | — | 未実施 | — | 保留 |
| 05-C | — | — | — | 未実施 | — | 保留 |
| 05-D | — | — | — | 未実施 | — | 保留 |

<details>
<summary>予想を書いたら開く　初版の期待結果</summary>

書籍IDを表示順に記しています。書名と各IDの出現回数も比べます。

| ケース | 初版 |
|---|---|
| 05-A | 105 |
| 05-B | 0件 |
| 05-C | 105 |
| 05-D | 101,102,103,104,105,106 |

</details>

## 4. 仕様変更に対応する

<details>
<summary>初版と記録を残してから追加依頼を開く</summary>

> 書籍が1冊も結び付いていない著者も調べてください。今の書籍一覧は維持し、著者ID・著者名を著者ID順で別にください。

初版を残して修正版（V2）を作ります。変える条件と維持する条件を一つずつ書き、同じ入力で全ケースを再確認してください。変更しない部分が引き続き正しく動くかを調べることを**回帰テスト**と呼びます。

著者側の作業欄です。下の閉じ括弧と最後の SELECT の間に、初版の `test_book_authors` 定義を先頭のカンマごと写します。最後の問い合わせを著者一覧用に書き換え、関連の変更は書籍側とそろえてください。

```sql
WITH test_authors (author_id, author_name) AS (
    SELECT 1, 'Aki' FROM dual
    UNION ALL
    SELECT 2, 'Ren' FROM dual
    UNION ALL
    SELECT 3, 'Sora' FROM dual
    UNION ALL
    SELECT 4, 'Yui' FROM dual
)
SELECT author_id, author_name
FROM test_authors
ORDER BY author_id;
```

</details>

<details>
<summary>ヒント3　変更の影響を考える</summary>

追加一覧で全件残したいのはどちらの表ですか。起点と照合するIDをセットで変えます。

</details>

<details>
<summary>修正版を作ったら開く　両版の比較と解答SQL</summary>

書籍IDを表示順に記しています。書名と各IDの出現回数も比べます。修正版は「書籍ID ／ 著者ID」の順です。著者名も照合してください。

| ケース | 初版 | 修正版 |
|---|---|---|
| 05-A | 105 | 105 ／ 4 |
| 05-B | 0件 | 0件 ／ 0件 |
| 05-C | 105 | 105 ／ 4 |
| 05-D | 101,102,103,104,105,106 | 101,102,103,104,105,106 ／ 1,2,3,4 |

C の101には著者2が残る。D は両方の一覧が全件になる。書籍側は LEFT JOIN と NOT EXISTS の2通りでID・件数・重複を比較する。関連がない理由までは断定しない。

[解答SQLを開く](course07_lesson05.sql)　基本例のSQLを1文ずつ自分のものと比べましょう。解答の1文目と2文目は両版で使える書籍一覧の別解です。修正版では3文目の著者一覧を追加します。IDの意味が異なるため、別々に渡します。

</details>

## 5. 同僚のSQLをレビューする

「(101,1) を外せば101は著者なし」「関連表全体が空なら調査すればよい」という二つの意見に、それぞれ反例を示しましょう。該当ケース、業務への影響、修正案を伝えましょう。

<details>
<summary>レビューコメント例</summary>

C では (101,2) が残るため101は対象外です。A では関連表に6行あっても105には1行もありません。著者側は著者IDを照合し、書籍側と別の一覧で報告します。

</details>

**発展課題**　同じ書名でIDの異なる2件を用意します。書名でまとめるとどの不備を見落とすでしょうか。

## 6. 担当者への完了報告を書く

両版のSQLとテスト記録、レビューコメントをそろえます。[評価基準](../../docs/practical_learning_method.md)を読み、担当者が次に取る行動を判断できる報告を書きましょう。

> 担当者様。今回の対象は［範囲］です。変更前後で［差分と理由］。紙上確認［結果］、実機確認［結果または未実施］、残件［次の対応］です。

<details>
<summary>自分の報告を書いたら開く　紙上確認までの報告例</summary>

書誌担当者様。基本例で関連が見つからないのは書籍105（Forests）と著者4（Yui）です。共著の101は対象外です。登録漏れかどうかは、書誌担当でご確認ください。以上は架空データからの予想です。実機確認は未実施です。

</details>

レビュー資料　[案件の詳細設計](../../docs/course07_detailed_design.md)・[テストデータ設計](../../docs/course07_test_data.md)

---

[← 前の課題](../lesson04_category_inventory/course07_lesson04.md) · [Course 07 一覧](../course07_README.md) · [次の課題 →](../lesson06_monthly_stocktake/course07_lesson06.md)
