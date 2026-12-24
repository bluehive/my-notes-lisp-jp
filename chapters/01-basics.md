---
type: Chapter
title: Common Lisp の基本
description: 変数と定数、関数定義、代入、入出力、数値、文字列
tags:
  - common-lisp
  - basics
---

# 第1章 Common Lisp の基本

この章では、Common Lisp の最小限の書き方を扱います。変数、関数、代入、入出力、数値、文字列の 6 つです。

前提として、SBCL をインストールし、`sbcl` コマンドが使える状態を想定しています。各節のコードは `examples/` のファイルにそのまま入っています。実行結果は SBCL 2.2.9 で確認したものです。

---

## 1. 変数と定数

Common Lisp の変数には、大きく 2 種類あります。スコープを限定しないグローバル変数（global variable）と、`let` などで局所的に作るローカル変数（local variable）です。この節ではグローバル変数を扱います。

### DEFVAR

`defvar` は変数を宣言します。値の引数を付けると、**その変数がまだ束縛されていないときだけ**代入します。

```lisp
(defvar *count*)
(defvar *count* 15)
```

1 行目は宣言だけで、値は与えていません。2 行目で初めて 15 が入ります。同じ名前で `(defvar *count* 99)` を評価しても、すでに束縛があるので値は変わりません。

名前の両端に `*`（earmuffs）を付けるのは、グローバル変数の慣習です。これは文法ではなく、人が読み分けるための習慣です。

なお、`defvar` などで宣言した変数を、Common Lisp の用語では特殊変数（special variable）と呼びます。束縛が動的スコープで働くためです。このノートでは「グローバル変数」とも呼びますが、同じものを指しています（`glossary.md` の「特殊変数」を参照）。

### DEFPARAMETER

`defparameter` は `defvar` と違い、**評価するたびに**値を代入します。

```lisp
(defparameter *count* 20)
```

開発中に定数を再設定したいときや、設定値の上書きを許したいときに使います。`defvar` は「既存の値があれば触らない」、`defparameter` は「常にこの値にする」と覚えると分かれ目が明確です。

### DEFCONSTANT

`defconstant` は定数を定義します。慣習として名前を `+` で挟みます。

```lisp
(defconstant +limit+ 100)
```

### 実行結果

`examples/ch01-01-variables.lisp` の出力です。

```text
defvar first: 15
defvar second: 15
defparameter: 20
defconstant: 100
```

> **補足** Python のモジュール変数は、再代入すれば素直に値が変わります。Common Lisp で再読み込みのたびに変わってほしくない値は `defvar`、変わってほしい値は `defparameter` と使い分けます。また、`defconstant` で定義した値を後から変えるのは未定義の動作とされているため、開発中に変更しそうな値には `defparameter` を使います。

---

## 2. 関数定義

関数は `defun` で定義します。

```lisp
(defun square (x)
  "X の 2 乗を返す。"
  (* x x))
```

- `square` が関数名です。
- `(x)` が引数リストです。
- 文字列はドキュメント文字列（documentation string）で、`documentation` で取り出せます。
- 本体の最後の式の値が、その関数の戻り値になります。

```lisp
(defun sum-and-scale (x y scale)
  "X と Y の和に SCALE を掛ける。"
  (* scale (+ x y)))
```

呼び出しは普通のリストと同じ形です。`(square 7)` は `49` を返します。

### 実行結果

`examples/ch01-02-functions.lisp` の出力です。

```text
square: 49
sum-and-scale: 150
docstring: "X の 2 乗を返す。"
```

> **補足** Common Lisp では、関数と変数に別々の名前空間があります（Lisp-2 と呼ばれます）。そのため、変数名として `list` を使っても、関数としての `list` はそのまま呼べます。Python のように変数と関数が同じ名前空間を共有する言語とはここが違います。

---

## 3. 代入と SETF

Common Lisp の代入は `setf`（set function）で行います。

```lisp
(let ((x 1))
  (setf x 10))
```

`setf` は代入先（place）に値を書き込み、**書き込んだ値を返します**。上の式の評価結果は `10` です。

`setf` の強みは、変数だけでなく、配列の要素やプロパティリストの値など、さまざまな「場所」に書けることです。

```lisp
(setf (aref vec 1) 20)
(setf (getf plist :b) 99)
```

`aref` は配列の要素、`getf` はプロパティリストの値を指す式です。`setf` はこの式から該当する書き込み手続きを見つけて、値を書き換えます。同じ書き方で読み出しと書き込みの両方ができるのが、この仕組みの狙いです。

### 実行結果

`examples/ch01-03-setf.lisp` の出力です。

```text
before: 1
setf-return: 10
after: 10
vector: #(1 20 3)
plist: (:A 1 :B 99)
```

---

## 4. 入出力

画面への出力には `format` を使います。第 1 引数が `t` のときは標準出力に出します。

```lisp
(format t "hello, ~A!~%" "world")
```

`~A` は値を人間向けに表示する指令（directive）、`~S` はプログラムから読み戻せる形で表示する指令です。`~%` は改行です。

`~D` は整数を 10 進で表示します。`~{...~}` はリストの要素を順に繰り返します。`~^` は要素が残っていないときの区切りを止めます。

```lisp
(format t "~{~A~^, ~}~%" '("a" "b" "c"))
```

出力先に `nil` を渡すと、画面に出さず、整形した結果を文字列として返します。

```lisp
(format nil "~A-~A" "x" "y")
```

### 実行結果

`examples/ch01-04-io.lisp` の出力です。

```text
hello, world!
"quoted"
3 items
Lisp has 4 letters
a, b, c
to-string: "x-y"
```

> **補足** Python の `print` は引数を文字列に変換して並べますが、Common Lisp の `format` は書式文字列で表示の形を決めます。文字列を `~A` で出すと前後の引用符は付かず、`~S` で出すと付きます。

---

## 5. 数値演算

Common Lisp の整数は桁数の上限がなく、結果が正確に求まる限り桁落ちしません。

```lisp
(* 123456789 987654321)
```

割り算の `/` は、割り切れないとき有理数（ratio）を返します。

```lisp
(/ 1 3)
```

浮動小数（float）に変換したいときは `float` を使います。

```lisp
(float 1/3)
```

演算子の多くは可変個の引数を取ります。`(+ 1 2 3)` は 6、`(/ 4)` は 1/4 です。

```lisp
(floor 17 5)
```

`floor` は商と余りを複数の値として返します。`format` の `~S` は最初の値（商）だけを表示します。負の数の剰余には `mod` と `rem` があり、符号の扱いが異なります。`mod` は割る数の符号に合わせ、`rem` は割られる数の符号に合わせます。

### 実行結果

`examples/ch01-05-numbers.lisp` の出力です。

```text
big: 121932631112635269
ratio: 1/3
float: 0.33333334
add: 6
reciprocal: 1/4
floor: 3
mod: 2
rem: -1
expt: 1267650600228229401496703205376
numeric=: T
```

> **補足** Python の `int` も桁数の上限がありませんが、`/` は浮動小数を返します。Common Lisp の `/` は有理数を返すので、精度を落とさずに割り算を続けられます。また、`=` は数値として等しいかを比べるので `(= 1 1.0)` は `T` です。

---

## 6. 文字列操作

文字列は文字のベクタ（vector）です。長さは `length`、1 文字は `char`、部分文字列は `subseq` で取り出します。

```lisp
(length "abc")
(char "abc" 0)
(subseq "abcdef" 1 4)
```

`subseq` の終端は「含まない」位置です。`(subseq "abcdef" 1 4)` は添字 1 から 3 までの `"bcd"` を返します。

文字列の連結は `concatenate` に結果の型を渡して行います。

```lisp
(concatenate 'string "foo" "bar")
```

比較は `string=`（大文字小文字を区別）と `string-equal`（区別しない）があります。文字列の一部を探すときは `search` を使い、見つかった位置を返します。

### 実行結果

`examples/ch01-06-strings.lisp` の出力です。

```text
length: 3
char: #\a
subseq: "bcd"
concat: "foobar"
string=: T
string= case: NIL
string-equal: T
upcase: "ABC"
search: 2
```

> **補足** Common Lisp の文字列は変更可能な配列です。Python の文字列のように不変ではありません。一方、文字列リテラルの内容を書き換えると未定義の動作になるので、書き換えたいときは `copy-seq` で複製してから扱います。

---

## まとめ

- グローバル変数は `defvar`、`defparameter`、`defconstant` を用途で使い分ける。
- 関数は `defun`。最後の式の値が戻り値になる。
- 代入は `setf`。変数以外の「場所」にも書ける。
- 出力は `format`。`~A` と `~S` の違いを押さえる。
- 数値は整数・有理数・浮動小数に分かれ、`/` は有理数を返す。
- 文字列は文字のベクタ。`subseq` の終端は含まない。

## 演習

1. `defvar` と `defparameter` の違いが分かる短いコードを書き、実行結果を予想してから確かめよ。
2. 2 つの数を受け取り、商と余りを `format` で 1 行に出力する関数を書け。
3. 文字列を受け取り、単語の数を数える関数を書け。空白の連続は 1 つの区切りとして扱え。
