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
| `ch02-01-type-predicates.lisp` | 第2章 2.1節 | 型述語と `typep` |
| `ch02-02-nil-t.lisp` | 第2章 2.2節 | `NIL` と `T`、真偽値 |
| `ch02-03-and-or.lisp` | 第2章 2.3節 | `and` と `or`、短絡評価 |
| `ch02-04-equality.lisp` | 第2章 2.4節 | `eq`、`eql`、`equal`、`equalp` |
| `ch02-05-block-progn.lisp` | 第2章 2.5節 | `progn` と `block` |
| `ch02-06-conditionals.lisp` | 第2章 2.6節 | `if`、`when`、`cond`、`case`、`typecase` |
| `slime-demo.lisp` | 第11章 | 数値・リスト・文字列・データ構造・再定義の題材 |
| `live-function-update.lisp` | 第12章 | 関数を再定義して呼び出し側の結果が変わる例 |
| `live-counter.lisp` | 第12章 | グローバル変数で状態を持つライブカウンター |
| `live-data-exploration.lisp` | 第12章 | リストとハッシュテーブルを REPL から調べる例 |

実行:

```bash
sbcl --script examples/ch01-01-variables.lisp
```
