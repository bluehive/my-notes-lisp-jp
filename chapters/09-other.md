---
type: Chapter
title: その他
description: ファイル入出力、パッケージ、その他の実用的な機能（ドラフト）
tags:
  - common-lisp
  - basics
status: draft
---

# 第9章 その他

この章はドラフトです。ファイルへの読み書き、パッケージによる名前空間の分け方、実用上よく使う機能を扱います。

コード例は `examples/` のファイルに分離してあり、実行結果は SBCL 2.2.9 で確認したものです。

## 9.1 ファイル入出力

### ファイルを開いて書く

ファイルへの書き込みは `with-open-file` を使います。ブロックを抜けるときにファイルが自動で閉じられます。

```lisp
(with-open-file (out "sample.txt"
                     :direction :output
                     :if-exists :supersede
                     :external-format :utf-8)
  (write-line "hello" out)
  (format out "number: ~D~%" 42))
```

`:direction` は `:input`、`:output`、`:io`、`:probe` のいずれかです。`:if-exists` は、ファイルがあるときの扱いを指定します。

| 指定 | 内容 |
| --- | --- |
| `:error` | エラーにする（`:output` の既定） |
| `:supersede` | 新しいファイルに置き換える（Python の `"w"` に近い） |
| `:append` | 末尾に追加する |
| `:overwrite` | 先頭から上書きする（元の末尾は切り詰められずに残る） |
| `:rename` / `:rename-and-delete` | 既存ファイルをリネームしてから作る |
| `nil` | 開かずに `NIL` を返す |

`:if-does-not-exist` で、ファイルがないときの扱いも指定できます（`:create`、`:error`、そしてキーワードでない `nil`）。`:external-format :utf-8` は処理系依存の指定です（SBCL では使えます）。相対パス名は `*default-pathname-defaults*` を基準に解決され、スクリプトのある場所とは限りません。バイナリ入出力には `:element-type '(unsigned-byte 8)` を指定します。

### ファイルを開いて読む

`read-line` は 1 行ずつ文字列として読みます。

```lisp
(with-open-file (in "sample.txt" :direction :input :external-format :utf-8)
  (loop for line = (read-line in nil nil)
        while line
        do (format t "~A~%" line)))
```

`read-line` の引数は `(read-line ストリーム eof-error-p eof-value)` の形です。第 2 引数 `eof-error-p` が真なら、ファイルの終わりでエラーを起こします。偽ならエラーにせず、第 3 引数 `eof-value` の値を返します。上の例は `nil nil` を渡しているので、ファイルの終わりで `nil` が返るまで読みます。

行の途中でファイルの終わりに達した場合は、エラーではなく、読み取った文字列が返ります（改行のない最終行など）。改行は取り除かれます。空行は `""` として返り、Common Lisp では真なので `while line` は続きます（Python では空文字列は偽です）。改行のない最終行では、第 2 値が真になります。

`read` は S 式を 1 つ読み取ります。`print` で書き出したデータを読み戻すときに使います。

```lisp
(with-open-file (out "data.sexp"
                     :direction :output
                     :if-exists :supersede)
  (with-standard-io-syntax
    (print '(1 2 3) out)))

(with-open-file (in "data.sexp")
  (with-standard-io-syntax
    (read in)))              ; => (1 2 3)
```

`with-standard-io-syntax` で囲むと、読み書きの設定（`*print-case*` など）が標準に固定されます。書き出しと読み戻しの両側で囲むと設定が揃います。`*package*` も固定されるため、読み戻したシンボルは `CL-USER` のものになります。

> **注意** `read` は `#.`（read-eval）で任意のコードを実行し得ます。信頼できないデータを読むときは `*read-eval*` を `nil` に束縛してください。シンボルがインターンされる副作用もあります。

ファイルの存在確認や削除には `probe-file` と `delete-file` を使います。

```lisp
(probe-file "sample.txt")     ; 存在すれば真名（truename）のパス名、なければ NIL
(delete-file "sample.txt")    ; 削除（対象が無いとエラー）
```

> **補足** `with-open-file` の外でファイルを開いたままにしないよう、必ずこの形で使います。エラーでブロックを抜けるときも、ファイルは閉じられます。

## 9.2 パッケージ

パッケージ（package）は、シンボルの名前空間です。同じ名前の関数や変数が衝突しないように分けます。

### 定義と切り替え

```lisp
(defpackage :my-app
  (:use :cl)
  (:nicknames :app)
  (:export :hello))

(in-package :my-app)

(defun hello ()
  "hello, world")
```

`defpackage` の指定は次のとおりです。

| 指定 | 内容 |
| --- | --- |
| `:use` | 取り込むパッケージ。`cl` を取り込むと Common Lisp の標準のシンボルが使える |
| `:export` | 外部に公開するシンボル |
| `:nicknames` | 別名 |
| `:shadow` | このパッケージのシンボルを、取り込んだパッケージのものより優先する |
| `:import-from` | 指定したパッケージのシンボルを取り込む |
| `:shadowing-import-from` | 衝突を解消する形でシンボルを取り込む |

`in-package` で、以降のコードを書くパッケージを切り替えます。ソースファイルの先頭に置くのが普通です。`in-package` はパッケージを作りません（無ければエラーになります）。読み取り済みのシンボルにも効きません。戻るときは `(in-package :cl-user)` と書きます。

### 外部から使う

エクスポートしたシンボルは、`パッケージ名:シンボル名` で参照できます。シングルコロンは「公開」、ダブルコロンは「非公開」を表します。

```lisp
(my-app:hello)            ; 公開されたシンボル
(my-app::internal-fn)     ; 公開されていないシンボル（非推奨）
```

`::` で読むと、その名前のシンボルがパッケージに存在しない場合、内部シンボルが読み取り時に新しく作られます。対照的に、公開されていないシンボルをシングルコロンで書くと読み取りエラーになります。上の `(my-app::internal-fn)` も、未定義ならシンボルだけ作られて未定義関数のエラーになります。存在するはずの内部シンボルを確かめる用途以外では使わないのが安全です。

`*package*` は現在のパッケージです。`(find-package :my-app)` で名前からパッケージを取得できます。`(symbol-package 'my-app:hello)` で、シンボルが属するパッケージを調べられます。

> **補足** `defpackage` を変更したあとに、すでに読み込んだパッケージの内容をどこまで反映できるかは、変更の種類と処理系によります（未確認）。開発中は、REPL を再起動してから読み込み直すのが確実です（第12章）。

## 9.3 その他の実用的な機能

### with-output-to-string

出力を文字列として受け取りたいときは `with-output-to-string` を使います。`format nil` で収まる場面も多いですが、複数の式の出力をまとめるときに便利です。

```lisp
(with-output-to-string (out)
  (format out "a=")
  (princ 1 out))            ; => "a=1"
```

### unwind-protect

エラーが起きても必ず後処理をしたいときは `unwind-protect` を使います。

```lisp
(unwind-protect
    (do-something)
  (cleanup))
```

本体が正常に終わっても、エラーで抜けても、後処理（`cleanup`）が実行されます。後処理の戻り値は捨てられます。ファイルの後始末など、`with-open-file` で書けない処理に使います。

### エラーの扱い

エラーを捕まえるには `handler-case` を使います。捕まえた場所までスタックを巻き戻してから処理します。

```lisp
(handler-case
    (/ 1 0)
  (division-by-zero (e)
    (format nil "error: ~A" e)))
```

`ignore-errors` は、エラーが起きたら第 1 値に `NIL`、第 2 値にコンディションを返す簡単な形です。

```lisp
(ignore-errors (/ 1 0))     ; => NIL と #<DIVISION-BY-ZERO ...> の2値
```

自分でエラーを起こすときは `error` を使います。

```lisp
(defun positive (n)
  (if (plusp n)
      n
      (error "must be positive: ~A" n)))
```

エラーを投げて、呼び出し側の `handler-case` で捕まえる、という流れが基本です。`error` に文字列を渡すと `simple-error` になります。種類で捕まえ分けるには `define-condition` でコンディションを定義します。再開可能なエラー処理（restart）は範囲が広いので、ここでは名前だけ挙げます。

### destructuring-bind

`destructuring-bind` は、リストを分割して変数に束縛します。

```lisp
(destructuring-bind (a b &rest rest) '(1 2 3 4)
  (list a b rest))          ; => (1 2 (3 4))
```

関数の引数リストと同じような書き方で、入れ子のリストも分割できます。

### 宣言と確認

- `declare` は関数本体や `let` の中で、型や最適化の情報を宣言します。例: `(declare (ignore x))`
- `declaim` は以降のコンパイル環境全体に対して宣言します（REPL セッションにも残ります）。例: `(declaim (optimize (speed 3) (safety 1)))`
- `time` で式の実行時間を測ります。`(time (loop for i below 1000000 sum i))`（出力先と形式は処理系依存）
- `trace` と `untrace` で、関数の呼び出しを表示します。`(trace foo)`（表示は処理系依存）

型や最適化の宣言は、処理系への約束です。`safety` を下げると型検査が省かれ、宣言と食い違う値が来た場合の動作は未定義になります（クラッシュを含む）。まずは正確に動くコードを書き、必要になってから検討します。

## 9.4 まとめ

- ファイルの読み書きは `with-open-file`。ブロックを抜けると自動で閉じる。
- `read-line` で行を、`read` で S 式を読む。データの保存には `with-standard-io-syntax` を使う。
- パッケージは `defpackage` と `in-package`。公開は `:`、非公開は `::`。
- `with-output-to-string`、`unwind-protect`、`handler-case`、`destructuring-bind` を押さえる。

## 9.5 演習

1. `with-open-file` でテキストファイルに 3 行書き、別の式で読み戻せ。
2. `defpackage` で `:export` を 1 つだけ持つパッケージを定義し、別のパッケージから呼び出せ。
3. `handler-case` でゼロ除算を捕まえ、メッセージを返す式を書け。
4. `with-output-to-string` で `(list 1 2 3)` を `~S` で文字列にせよ。

## 9.6 参考

- 第2章 [02-logic-and-equality.md](02-logic-and-equality.md)
- 第5章 [05-functions.md](05-functions.md)
- 第7章 [07-sequences.md](07-sequences.md)
- 第8章 [08-data-structures.md](08-data-structures.md)
- 第12章 [12-live-programming.md](12-live-programming.md)
