# 初めての実行と、途中からの再開

[全コース](../README.md) · [データベースの安全ガイド](database_safety.md) · [Oracle 環境](oracle_environment.md)

## 最初の5分

接続がまだなら[書店からの依頼](development_workflow.md)で対象を紙に書き出します。準備済みの学習環境がある場合は、管理者の操作を省略します。

SQL Developer の学習用ワークシートで次の1文を選び、Ctrl+Enter で実行します。DUAL は1行の結果を試すために使える Oracle の表です。

```sql
SELECT SYS_CONTEXT('USERENV', 'SESSION_USER') AS login_user,
       SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') AS current_schema_name,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV', 'ISDBA') AS is_dba
FROM dual;
```

左から SQL_LAB、SQL_LAB、FREEPDB1、FALSE の1行を期待します。接続名だけでは判定できません。違っていたら実行を止めて管理者に確認します。

```sql
SELECT 'Hello, SQL!' AS message, 2 + 3 AS total FROM dual;
```

MESSAGE と TOTAL の2列、1行で Hello, SQL! と 5 が出れば最初の確認は完了です。3 を 8 に変えると何が変わるでしょう。

## どこで何を実行するか

| 場所 | 入力と確認 |
|---|---|
| SQL Developer | Ctrl+Enter は選択した1文、F5 はスクリプト実行です。未選択の F5 で後続の変更文まで流さないよう注意します。 |
| PowerShell | フォルダー移動、logs の用意、SQL*Plus の起動に使います。手順は Windows の例です。ほかの OS でも開始位置は同じです。 |
| SQL*Plus | 接続後に `SHOW USER` と `SHOW CON_NAME` で再確認します。`@ファイル名.sql` で教材を実行します。クライアント命令を含む教材は SQL*Plus 前提です。 |

Course 01〜03・06 は各 Lesson のフォルダー、04〜05 はリポジトリ直下から始めます。例えば Course 02 Lesson 01 のフォルダーで `sqlplus SQL_LAB@//localhost:1521/FREEPDB1` を起動し、非表示の入力欄で認証します。接続先が上の条件を満たし、learning_topics がある場合に限り `@course02_lesson01.sql` を実行します。localhost は手元の学習環境の例です。

**専用の新規セッションを使います。** 自動確定を無効にし、ほかの作業を混ぜません。失敗時の終了処理は未確定の作業全体を取り消し得ます。SPOOL は出力の保存です。保存先がない場合や同名ログがある場合は中止し、保存先を準備するか旧ログを別名で保管します。ログは公開しません。

## コースごとの再開地点

| Course | 初回の準備・終了時の確認 | 途中で止まったら |
|---|---|---|
| 01 | 管理者だけが空の専用環境にユーザーを作成します。FREEPDB1_DATA と TEMP が前提です。作成後は管理者が同じ PDB で `PASSWORD SQL_LAB` を対話実行します。Lesson 05 で5行を残します。 | 表領域が違う場合は管理者に相談します。既存ユーザーの再作成やパスワードの再設定は不要です。 |
| 02 | Lesson 02 の setup で15冊、04 の setup で副題7件。各1回だけです。 | [WITH で復習](course02_replay.md)。既存の books を消しません。 |
| 03 | Lesson 02 の setup で category を category_id に移行します。04 の setup でカテゴリ60と著者509を追加します。 | 移行後の Lesson 01 は[復習用の15冊](course02_replay.md)を使います。移行前に復元可能な控えを用意します。途中の DDL は残るため、列名、件数、対応関係を照合してから再開します。 |
| 04 | 01〜04 は取り消し、05 は確定後に削除して再確定、06 は練習表の作成と削除です。 | 05 では `SELECT book_id, title FROM books WHERE book_id = 5903;` で残存を確認します。出所不明の行は削除しません。 |
| 05 | 同じデータで書き換え前後を比較します。 | 件数、差分、重複、並び順のどれが変わったか切り分けます。 |
| 06 | 02〜06 では各回の専用オブジェクトを作成します。 | 作成済みなら参照だけで復習します。cleanup は所有者・名前・中身・依存先・控えを確認した場合だけ使います。 |
| 07 | 各 WITH から末尾まで1文ずつ、架空データで検証します。 | [作業シート](practice_sheet.md)で、入力と版をそろえて比較します。 |

setup は準備、cleanup は削除です。どちらも本文の実行例との二重実行を避けます。確認入力は 1 で続行、空欄で中止です。DDL（表の作成・削除など）や COMMIT 後の変更は ROLLBACK で戻せません。エラー番号、最後に成功した手順、想定と実際の件数を記録し、最初からの再実行を避けます。

## 結合で行数が変わったら

```text
カテゴリ 1 ── 複数の本
本 1 ── 複数の著者対応行 ── 1 著者
```

Course 03 の初期状態では本は15冊、書籍と著者の組は16組です。例えば本 A に著者 X と Y がいれば A が2行になります。A の在庫が3冊なら、結合後にそのまま足すと6冊です。「1行は本か、著者との組か」を先に決めます。
