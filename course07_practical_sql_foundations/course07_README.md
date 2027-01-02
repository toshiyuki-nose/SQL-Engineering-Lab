# Course 07 — Practical SQL Foundations

[全コース](../README.md) · [実行前の確認](../docs/learning_guide.md)

実表の準備は不要です。依頼票を読み、解答を開く前に対象と対象外を1件ずつ書きます。

- [01　BOOK-001 在庫未確認書籍の調査](lesson01_unverified_stock/course07_lesson01.md)
- [02　BOOK-002 発注候補の優先順位](lesson02_reorder_priority/course07_lesson02.md)
- [03　BOOK-003 店頭の書籍検索](lesson03_book_search/course07_lesson03.md)
- [04　BOOK-004 カテゴリ別在庫の集計](lesson04_category_inventory/course07_lesson04.md)
- [05　BOOK-005 著者との関連がない書籍の調査](lesson05_missing_author_links/course07_lesson05.md)
- [06　BOOK-006 月次棚卸しの引き渡し](lesson06_monthly_stocktake/course07_lesson06.md)


## 書店の開発担当として最初の依頼を受ける

発注リストから外れた本があります。売り切れなのか、棚をまだ数えていないのかで、次に動く人が変わります。[BOOK-001 の依頼票](lesson01_unverified_stock/course07_lesson01.md)を読み、まず店員に聞きたいことを二つ書いてみましょう。架空の書籍6件が題材です。紙とペンで始められます。

## 案件一覧

| 依頼票 | 身につける判断 | レビューで示すもの |
|---|---|---|
| [BOOK-001 在庫未確認書籍の調査](lesson01_unverified_stock/course07_lesson01.md) | 0冊と未入力を区別する | 103と104で対応が違う理由 |
| [BOOK-002 発注候補の優先順位](lesson02_reorder_priority/course07_lesson02.md) | 「未満」と「以下」を使い分ける | 3冊の本と同数の本の表示順 |
| [BOOK-003 店頭の書籍検索](lesson03_book_search/course07_lesson03.md) | 検索する列と売場を限定する | 別売場の混入を防ぐテスト |
| [BOOK-004 カテゴリ別在庫の集計](lesson04_category_inventory/course07_lesson04.md) | 種類と冊数を分けて数える | 空の売場と全件未確認の売場の違い |
| [BOOK-005 著者との関連がない書籍の調査](lesson05_missing_author_links/course07_lesson05.md) | 書籍側と著者側の両方向を調べる | 2通りの書籍一覧の照合と著者一覧 |
| [BOOK-006 月次棚卸しの引き渡し](lesson06_monthly_stocktake/course07_lesson06.md) | 理由を残しつつ書籍ごとの担当を一つに決める | 担当別明細と店長用集計を突き合わせた結果 |

## 進め方

1. **依頼を確認する**　依頼票（ticket）から、対象、対象外、一覧の1行が表すものを考えます。質問を書いてから担当者の回答を開きます。
2. **予想して実装する**　入力例を手で追い、期待する行と順序を書きます。教材内の入力用SQLを自分の作業欄に写し、初版（V1）を組み立てます。解答SQLは照合の段階で開きます。
3. **変更に対応する**　初版と記録を残して追加依頼を読み、修正版（V2）を作ります。変更しなかった条件も再確認する作業を回帰テスト（regression test）と呼びます。
4. **引き渡す**　両版のSQL、ケースごとの記録、レビューコメント、担当者への報告をそろえ、[評価基準](../docs/practical_learning_method.md)と比べます。

列の選択と絞り込みは [Course 02](../course02_sql_fundamentals/course02_README.md)、結合は [Course 03](../course03_multiple_tables_and_relationships/course03_README.md)、CASE 式や WITH 句は [Course 05](../course05_advanced_sql_queries/course05_README.md) で復習できます。[発注リストの短い演習](../docs/development_workflow.md)から試すこともできます。

## 安全に試すために

実機利用は承認後に限ります。[安全ガイド](../docs/database_safety.md)と [SQL 記述規約](../docs/sql_standards.md)を確認してください。ログインユーザーと現在のスキーマはともに SQL_LAB、接続先は FREEPDB1 です。入力は WITH 句と DUAL で用意します。既存表の更新や後片付けは不要です。

## 教材の検証状況

全6案件の教材と解答SQLを作成済みです。前回の Oracle 実機レビューでは解答19文の基本例を確認し、入力違いを含む帳票・方式別の照合は82件すべて一致しました。[テスト設計](../docs/course07_test_data.md)の29ケースのうち、03-F・03-G は検索前に差し戻すため、SQLの実行対象から外しています。教材内の「未実施」は学習者自身の記録欄です。
