# my-notes-lisp-jp

Common Lisp を日本語で学ぶための独立した解説・学習ノートです。

英語の入門資料を参考にしていますが、逐語訳ではありません。技術的な概念と学習上の要点を、日本語の読者向けに再構成し、独自の文章と独自のコード例でまとめています。

## 対象読者

- Common Lisp を学び始めた日本語話者
- Python など、他のプログラミング言語の経験がある人
- 構文の一覧ではなく「なぜその機能があるのか」「どんな場面で使うのか」を知りたい人

## 章一覧

| 章 | ファイル | 内容 | 状態 |
| --- | --- | --- | --- |
| 01 | [chapters/01-basics.md](chapters/01-basics.md) | 変数と定数、関数定義、代入と SETF、入出力、数値、文字列 | 公開 |
| 02 | [chapters/02-logic-and-equality.md](chapters/02-logic-and-equality.md) | 型判定、NIL と T、AND と OR、等価性、BLOCK と PROGN、条件分岐 | ドラフト |
| 03 | [chapters/03-looping.md](chapters/03-looping.md) | DOLIST、DOTIMES、DO、LOOP | ドラフト |
| 04 | [chapters/04-local-variables-and-functions.md](chapters/04-local-variables-and-functions.md) | LET と LET*、LABELS、スコープと束縛 | ドラフト |
| 05 | [chapters/05-functions.md](chapters/05-functions.md) | LAMBDA、関数の引数、Multiple Values、APPLY と FUNCALL、高階関数 | ドラフト |
| 06 | [chapters/06-lists.md](chapters/06-lists.md) | CONS、CAR、CDR、リスト操作、PUSH と POP、連想リスト | ドラフト |
| 07 | [chapters/07-sequences.md](chapters/07-sequences.md) | 配列、シーケンス操作、キーワード引数 | ドラフト |
| 08 | [chapters/08-data-structures.md](chapters/08-data-structures.md) | ハッシュテーブル、構造体、CLOS | ドラフト |
| 09 | [chapters/09-other.md](chapters/09-other.md) | ファイル入出力、パッケージ、その他の実用的な機能 | ドラフト |
| 10 | [chapters/10-emacs-and-slime.md](chapters/10-emacs-and-slime.md) | Emacs と SLIME の仕組み、基本操作 | 公開 |
| 11 | [chapters/11-repl-driven-development.md](chapters/11-repl-driven-development.md) | REPL 駆動開発の進め方と評価コマンドの違い | 公開 |
| 12 | [chapters/12-live-programming.md](chapters/12-live-programming.md) | 実行中の関数とデータを変更するライブプログラミング | 公開 |
| 13 | [chapters/13-metaprogramming-and-abstraction.md](chapters/13-metaprogramming-and-abstraction.md) | メタプログラミングと計算の抽象化（おまけ） | 公開 |
| 14 | [chapters/14-how-to-code-design-recipe.md](chapters/14-how-to-code-design-recipe.md) | 小さなコードの設計レシピ（おまけ） | 公開 |

第 2 章から第 9 章はドラフト版です。内容の確認とレビューを経て更新します。ドラフト章のコード例は `examples/` に分離し、`tests/` で SBCL 2.2.9 の実行結果と照合しています。

## チートシート

| ファイル | 内容 |
| --- | --- |
| [cheatsheets/emacs-basics.md](cheatsheets/emacs-basics.md) | Emacs 標準の基本キー操作 |
| [cheatsheets/slime-cheatsheet.md](cheatsheets/slime-cheatsheet.md) | SLIME の操作を目的別にまとめた一覧 |
| [cheatsheets/repl-workflow.md](cheatsheets/repl-workflow.md) | REPL 開発の手順と評価コマンドの使い分け |

## 構成

| パス | 内容 |
| --- | --- |
| `chapters/` | 章ごとの解説 |
| `cheatsheets/` | キー操作と手順の一覧 |
| `examples/` | 章に対応する実行可能なサンプルコード |
| `tests/` | サンプルの実行結果を照合するテスト |
| `wiki/` | SQ3R 構成の Wiki 掲載用プレテキスト（生成物。手順は `wiki/README.md`） |
| `tools/build-wiki-pretext.py` | `chapters/` から `wiki/` を生成するスクリプト |
| `glossary.md` | 用語集（日英対訳） |
| `SOURCES.md` | 参考にした資料とライセンスの記録 |
| `NOTICE.md` | 権利表示と出典の扱い |
| `CONTRIBUTING.md` | 執筆・貢献のルール |

## 動かし方

SBCL（動作確認は 2.2.9）を前提にしています。Emacs と SLIME の章は Emacs 29.3 と SLIME 2.32 のキーマップで確認しました。

```bash
sbcl --script examples/ch01-01-variables.lisp
bash tests/run-tests.sh
```

## ライセンス

このリポジトリで新規に書いた文章とコードは BSD 2-Clause License です（`LICENSE` を参照）。
BSD 2-Clause License は第三者の著作物には適用されません。参考資料の著作権は、それぞれの原著作者に帰属します。詳細は `NOTICE.md` と `SOURCES.md` を参照してください。

## 参考資料

主な参考資料は `SOURCES.md` に一覧があります。原著 `ashok-khanna/lisp-notes` はライセンス条件が明示されていないため、その文章とコードは使用せず、話題の選択と章立ての参考にとどめています。
