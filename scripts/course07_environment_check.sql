-- Course 07 / Phase 3-3 | Oracle Database 23ai Free | PRE-EXECUTION REVIEW
-- 全文をレビュー用コメントに格納。ファイルを一括実行しない。
-- この資料は接続・実行の許可ではない。事前承認後に限り、各枠内の
-- SELECT または WITH から末尾のセミコロンまでを1文ずつ選択する。
-- 接続、設定変更、ログ出力、トランザクション制御、切断は含めない。
-- 参照: docs/database_safety.md / docs/oracle_environment.md
--       docs/course07_detailed_design.md
--
-- 1. 接続先のホストとサービスを手元で照合。通常権限の新しい演習用接続を使う。
-- 2. Q01 の結果が一致してから Q02〜Q05。接続を変えたら必ず Q01 に戻る。
-- 3. 表・列・キーが一致し、件数集計の承認がある場合だけ Q06 以降へ進む。
-- 4. エラー、想定外の対象、著しい規模差、長時間の応答待ちがあれば停止。
--    追加権限の取得、修正、再実行、終了処理を自動で行わない。
-- 5. 共有するのは照合結果と必要な集計値だけ。出力原本や接続情報は共有しない。
--
-- A. 接続先の確認
-- Q01 | 全案件 | セッションの属性と固定文字列だけを照合し、値自体は表示しない。
-- 4列とも OK が必要。接続先が同名の別サーバーでないことは別途確認する。
/*
SELECT
    CASE WHEN SYS_CONTEXT('USERENV', 'SESSION_USER') = 'SQL_LAB'
         THEN 'OK' ELSE 'STOP' END AS login_check,
    CASE WHEN SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') = 'SQL_LAB'
         THEN 'OK' ELSE 'STOP' END AS schema_check,
    CASE WHEN SYS_CONTEXT('USERENV', 'CON_NAME') = 'FREEPDB1'
         THEN 'OK' ELSE 'STOP' END AS pdb_check,
    CASE WHEN SYS_CONTEXT('USERENV', 'ISDBA') = 'FALSE'
         THEN 'OK' ELSE 'STOP' END AS non_sysdba_check
FROM sys.dual;
*/

-- B. 自分のスキーマの定義だけを調べる。まだ業務データを集計しない。
-- Q02 | 全案件 | 同名のビューや別スキーマの表を前提にしないため、通常表の存在を確認。
-- 4行かつ TEMPORARY が全行 N であること。欠落時は Q06 以降を実行しない。
/*
SELECT table_name, temporary
FROM sys.user_tables
WHERE table_name IN ('BOOKS', 'CATEGORIES', 'AUTHORS', 'BOOK_AUTHORS')
ORDER BY table_name;
*/

-- Q03 | 全案件 | 使用する11列だけの型、文字列長、NULL可否、照合順序を確認。
-- BOOKS 5列、他3表は各2列。文字列は VARCHAR2、他は NUMBER を想定。
-- TITLE、SUBTITLE、STOCK は NULL 可。文字列長の単位は B=バイト、C=文字。
-- COLLATION だけで検索の大小文字動作を断定せず、後日の BOOK-003 で実測する。
/*
SELECT
    table_name, column_name, data_type, char_length, char_used,
    data_precision, data_scale, nullable, collation
FROM sys.user_tab_columns
WHERE (table_name = 'BOOKS'
       AND column_name IN ('BOOK_ID', 'TITLE', 'SUBTITLE', 'STOCK', 'CATEGORY_ID'))
   OR (table_name = 'CATEGORIES' AND column_name IN ('CATEGORY_ID', 'CATEGORY_NAME'))
   OR (table_name = 'AUTHORS' AND column_name IN ('AUTHOR_ID', 'AUTHOR_NAME'))
   OR (table_name = 'BOOK_AUTHORS' AND column_name IN ('BOOK_ID', 'AUTHOR_ID'))
ORDER BY table_name, column_id;
*/

-- Q04 | BOOK-004〜006 | 結合時の重複や不正な関連を防ぐキーを列単位で確認。
-- P=主キー、R=外部キー、U=一意、C=検査（NOT NULL を含む）。
-- 主キー4組、外部キー3組が目安。制約名単位で数える。複合キーは複数行。
-- 外部キーは列位置で同一所有者の参照先と対応付ける。想定外の参照先は調査を保留。
-- STATUS=ENABLED、VALIDATED=VALIDATED を確認。検査式や行データは表示しない。
/*
SELECT
    c.table_name, c.constraint_name, c.constraint_type,
    k.position, k.column_name,
    p.table_name AS parent_table, p.column_name AS parent_column,
    c.status, c.validated
FROM sys.user_constraints c
JOIN sys.user_cons_columns k
    ON k.constraint_name = c.constraint_name AND k.table_name = c.table_name
LEFT JOIN sys.user_cons_columns p
    ON c.constraint_type = 'R'
   AND c.r_owner = 'SQL_LAB'
   AND p.constraint_name = c.r_constraint_name
   AND p.position = k.position
   AND p.table_name IN ('BOOKS', 'CATEGORIES', 'AUTHORS', 'BOOK_AUTHORS')
WHERE c.table_name IN ('BOOKS', 'CATEGORIES', 'AUTHORS', 'BOOK_AUTHORS')
  AND c.constraint_type IN ('P', 'R', 'U', 'C')
ORDER BY c.table_name, c.constraint_name, k.position, k.column_name;
*/

-- Q05 | 補足・後続コース | 索引の列順と状態を台帳と照合。性能測定や索引作成はしない。
-- 索引数は列数と異なる。台帳との差は記録だけにとどめる。
/*
SELECT
    i.table_name, i.index_name, i.uniqueness, i.status, i.visibility,
    k.column_position, k.column_name, k.descend
FROM sys.user_indexes i
LEFT JOIN sys.user_ind_columns k
    ON k.index_name = i.index_name AND k.table_name = i.table_name
WHERE i.table_owner = 'SQL_LAB'
  AND i.table_name IN ('BOOKS', 'CATEGORIES', 'AUTHORS', 'BOOK_AUTHORS')
ORDER BY i.table_name, i.index_name, k.column_position;
*/

-- C. 4表の集計。入力は実機の現在値。教材の架空の6冊や過去の月末値とは別。
-- Q06 | 全案件 | 4表の件数を同一文で確認。台帳値は過去の参考情報で、合格基準ではない。
-- COUNT(*) は表全体を読む可能性がある。小規模な演習環境と確認できた場合に限定。
/*
SELECT 'BOOKS' AS table_name, COUNT(*) AS row_count FROM sql_lab.books
UNION ALL
SELECT 'CATEGORIES', COUNT(*) FROM sql_lab.categories
UNION ALL
SELECT 'AUTHORS', COUNT(*) FROM sql_lab.authors
UNION ALL
SELECT 'BOOK_AUTHORS', COUNT(*) FROM sql_lab.book_authors;
*/

-- Q07 | BOOK-001・002 | 在庫未入力、売り切れ、発注条件の境目が揃うかを件数で確認。
-- STOCK_NULL から GT_3 までの6区分の和は全件数。負数・小数は別途確認し、補正しない。
-- FRACTIONAL は他区分と重なる。0件の区分は架空データで補う候補。
/*
SELECT
    COUNT(*) AS total_books,
    COUNT(CASE WHEN stock IS NULL THEN 1 END) AS stock_null,
    COUNT(CASE WHEN stock < 0 THEN 1 END) AS negative_stock,
    COUNT(CASE WHEN stock = 0 THEN 1 END) AS stock_zero,
    COUNT(CASE WHEN stock > 0 AND stock < 3 THEN 1 END) AS between_0_and_3,
    COUNT(CASE WHEN stock = 3 THEN 1 END) AS stock_3,
    COUNT(CASE WHEN stock > 3 THEN 1 END) AS gt_3,
    COUNT(CASE WHEN stock <> TRUNC(stock) THEN 1 END) AS fractional
FROM sql_lab.books;
*/

-- Q08 | BOOK-001・003 | 書名・副題を出力せず、検索と未入力検査に使える条件を確認。
-- TITLE_OR_STOCK_NULL は両方 NULL でも1件。BOTH_TEXT_PRESENT は両列とも登録済みの件数。
-- 同じ検索語への一致やカテゴリ内の分布は保証しない。
/*
SELECT
    COUNT(CASE WHEN title IS NULL THEN 1 END) AS title_null,
    COUNT(CASE WHEN subtitle IS NULL THEN 1 END) AS subtitle_null,
    COUNT(CASE WHEN title IS NULL AND stock IS NULL THEN 1 END) AS title_and_stock_null,
    COUNT(CASE WHEN title IS NULL OR stock IS NULL THEN 1 END) AS title_or_stock_null,
    COUNT(CASE WHEN title IS NOT NULL AND subtitle IS NOT NULL THEN 1 END) AS both_text_present
FROM sql_lab.books;
*/

-- Q09 | BOOK-004・006 | カテゴリ別に件数と冊数を分ける。書名・カテゴリ名は出さない。
-- 登録0件なら0冊、全件未確認なら NULL、一部未確認なら確認済み分だけを合計。
-- カテゴリ行数と登録件数の合計を Q06 に照合する。
/*
SELECT
    c.category_id,
    COUNT(b.book_id) AS registered_books,
    CASE WHEN COUNT(b.book_id) = 0 THEN 0 ELSE SUM(b.stock) END AS known_copies,
    COUNT(b.book_id) - COUNT(b.stock) AS unknown_books
FROM sql_lab.categories c
LEFT JOIN sql_lab.books b
    ON b.category_id = c.category_id
GROUP BY c.category_id
ORDER BY c.category_id;
*/

-- Q10 | BOOK-005 | 書籍ごとに著者数を先に集計し、共著の二重計上を避ける。
-- 最初の3列の合計は全書籍数。最後の列は別軸の「関連書籍なしの著者数」。
/*
WITH author_counts AS (
    SELECT b.book_id, COUNT(DISTINCT ba.author_id) AS author_count
    FROM sql_lab.books b
    LEFT JOIN sql_lab.book_authors ba
        ON ba.book_id = b.book_id
    GROUP BY b.book_id
), book_summary AS (
    SELECT
        COUNT(CASE WHEN author_count = 0 THEN 1 END) AS no_author,
        COUNT(CASE WHEN author_count = 1 THEN 1 END) AS one_author,
        COUNT(CASE WHEN author_count > 1 THEN 1 END) AS multiple_authors
    FROM author_counts
), author_summary AS (
    SELECT COUNT(*) AS authors_without_books
    FROM sql_lab.authors a
    WHERE NOT EXISTS (
        SELECT 1 FROM sql_lab.book_authors ba WHERE ba.author_id = a.author_id
    )
)
SELECT
    b.no_author, b.one_author, b.multiple_authors, a.authors_without_books
FROM book_summary b
CROSS JOIN author_summary a;
*/

-- Q11 | BOOK-006 | 現在のデータで確認待ちを優先する分類が成立するか検査。
-- 判定不能な負数・小数は INVALID に隔離し、0件でなければ分類の採用を保留。
-- 集計だけを返す。発注、在庫変更、過去時点の復元は一切行わない。
/*
WITH classified AS (
    SELECT
        CASE
            WHEN b.stock < 0 OR b.stock <> TRUNC(b.stock) THEN 'INVALID'
            WHEN b.stock IS NULL OR b.title IS NULL OR NOT EXISTS (
                SELECT 1 FROM sql_lab.book_authors ba WHERE ba.book_id = b.book_id
            ) THEN 'REVIEW'
            WHEN b.stock <= 3 THEN 'REORDER'
            ELSE 'OTHER'
        END AS bucket
    FROM sql_lab.books b
)
SELECT
    COUNT(*) AS total_books,
    COUNT(CASE WHEN bucket = 'REVIEW' THEN 1 END) AS pending_review,
    COUNT(CASE WHEN bucket = 'REORDER' THEN 1 END) AS reorder_candidates,
    COUNT(CASE WHEN bucket = 'OTHER' THEN 1 END) AS other_books,
    COUNT(CASE WHEN bucket = 'INVALID' THEN 1 END) AS invalid_stock
FROM classified;
*/

-- 実行記録の項目: Q番号、確認日時、期待値、実測値、差異、判断（使用可／保留／未実行）。
-- 別々の文の間にデータが変わり得る。集計差が出ても自動で修正・再実行しない。
