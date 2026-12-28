# examples

章に対応するサンプルコードです。

| ファイル | 対応する章 | 内容 |
| --- | --- | --- |
| `ch01-01-variables.lisp` | 第1章 1節 | グローバル変数と定数 |
| `ch01-02-functions.lisp` | 第1章 2節 | 関数定義とドキュメント文字列 |
| `ch01-03-setf.lisp` | 第1章 3節 | SETF による代入 |
| `ch01-04-io.lisp` | 第1章 4節 | FORMAT による入出力 |
| `ch01-05-numbers.lisp` | 第1章 5節 | 整数・有理数・浮動小数の演算 |
| `ch01-06-strings.lisp` | 第1章 6節 | 文字列操作 |
| `ch02-*.lisp` | 第2章 | 型判定、NILとT、ANDとOR、等価性、BLOCKとPROGN、条件分岐 |
| `ch03-*.lisp` | 第3章 | DOLISTとDOTIMES、DO、LOOP、RETURN |
| `ch04-*.lisp` | 第4章 | LETとLET*、LABELS、スコープ |
| `ch05-*.lisp` | 第5章 | LAMBDA、引数、複数値、APPLYとFUNCALL、高階関数 |
| `ch06-*.lisp` | 第6章 | CONS、リスト操作、PUSHとPOP、連想リスト |
| `ch07-*.lisp` | 第7章 | 配列、シーケンス操作、キーワード引数 |
| `ch08-*.lisp` | 第8章 | ハッシュテーブル、構造体、CLOS |
| `ch09-*.lisp` | 第9章 | ファイル入出力、パッケージ、その他の機能 |
| `slime-demo.lisp` | 第11章 | 数値・リスト・文字列・データ構造・再定義の題材 |
| `live-function-update.lisp` | 第12章 | 関数を再定義して呼び出し側の結果が変わる例 |
| `live-counter.lisp` | 第12章 | グローバル変数で状態を持つライブカウンター |
| `live-data-exploration.lisp` | 第12章 | リストとハッシュテーブルを REPL から調べる例 |

実行:

```bash
sbcl --script examples/ch01-01-variables.lisp
```
