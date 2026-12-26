---
type: Chapter
title: 論理と等価性
description: 型判定、NIL と T、論理演算、等価性の比較、BLOCK と PROGN、条件分岐（ドラフト）
tags:
  - common-lisp
  - basics
status: draft
---

# 第2章 論理と等価性

この章はドラフトです。値が真か偽か、2 つの値が等しいかを判定する方法と、条件で処理を分ける書き方を扱います。

各節のコードは `examples/` のファイルに対応させています。実行結果は SBCL 2.6.10 で確認したものです。

## 2.1 型判定

値がどの型か調べるには、型述語（type predicate）を使います。終わりに `p` の付く名前が述語です。

| 関数 | 真になる値 |
| --- | --- |
| `integerp` | 整数 |
| `numberp` | 数値全般（整数・有理数・浮動小数・複素数） |
| `stringp` | 文字列 |
| `symbolp` | シンボル |
| `consp` | コンスセル（空でないリストやドット対） |
| `listp` | リスト（`NIL` を含む） |
| `null` | `NIL` |
| `characterp` | 文字 |
| `vectorp` | ベクタ |
| `functionp` | 関数 |

```lisp
(integerp 3)
(integerp "3")
(numberp 3/2)
(stringp "abc")
(consp '(1 2))
(consp nil)
(null nil)
```

任意の型を指定して調べる `typep` もあります。

```lisp
(typep 3 'integer)
(typep 3.0 'integer)
(typep "abc" '(or string symbol))
```

`listp` が `NIL` にも真を返す点に注意します。空でないリストだけを調べたいときは `consp` を使います。

> **補足** Python では `isinstance(3, int)` のように型を調べます。Common Lisp には型ごとの述語が用意されているため、用途に合わせて関数を選ぶことになります。

### 実行結果

`examples/ch02-01-type-predicates.lisp` の出力です。

```text
integerp 3: T
integerp "3": NIL
numberp 3/2: T
stringp "abc": T
consp '(1 2): T
consp nil: NIL
null nil: T
listp nil: T
typep 3 integer: T
typep 3.0 integer: NIL
typep "abc" string-or-symbol: T
```

## 2.2 NIL と T

`NIL` は「偽」と「空リスト」の両方を表す特別なシンボルです。

```lisp
(eq nil '())
(listp nil)
```

`T` は「真」を表すシンボルです。ただし、Common Lisp の条件判断は `T` かどうかではなく、`NIL` かどうかで決まります。`NIL` 以外の値はすべて真として扱われます（一般化された真偽値、generalized boolean）。

```lisp
(if 0 :true :false)
(if "" :true :false)
(if nil :true :false)
(not nil)
(not 0)
```

`not` は `NIL` なら `T`、それ以外は `NIL` を返します。

### 実行結果

`examples/ch02-02-nil-t.lisp` の出力です。

```text
eq nil '(): T
listp nil: T
if 0: :TRUE
if empty-string: :TRUE
if nil: :FALSE
not nil: T
not 0: NIL
```

**Python と比べる: 真偽値**

```python
bool(0)      # False
bool("")     # False
bool(None)   # False
bool([])     # False
```

- Lisp で偽になるのは `NIL` だけです。`0` や空文字列も真です。
- ただし `NIL` は偽であると同時に空リストです。Python の `False`、`[]`、`None` と単純に対応させません。

## 2.3 AND と OR

`and` は左から順に評価し、最初の `NIL` の値を返します。すべて真なら、最後の値が結果になります。

```lisp
(and)
(and 1 2 3)
(and 1 nil 3)
```

`or` は、最初に真になった値を返します。すべて偽なら `NIL` です。

```lisp
(or)
(or nil 2 3)
(or nil nil)
```

どちらも途中で結果が決まった時点で残りの引数を評価しません（短絡評価）。`not` は `NIL` なら `T`、それ以外は `NIL` を返します。

> **補足** Python の `and` と `or` も値を返す点は似ていますが、偽になる値の範囲が違います。Python では `0` や空文字列も偽ですが、Common Lisp では `NIL` だけが偽です。

### 実行結果

`examples/ch02-03-and-or.lisp` の出力です。短絡評価の確認では、評価されなかった側の `incf` が実行されないため `n` は `0` のままです。

```text
and: T
and 1 2 3: 3
and 1 nil 3: NIL
or: NIL
or nil 2 3: 2
or nil nil: NIL
and short-circuit: NIL n=0
or short-circuit: 5 n=0
```

## 2.4 等価性: EQ、EQL、EQUAL、EQUALP

「等しい」の意味は 1 つではありません。用途に応じて 4 つの関数を使い分けます。

| 関数 | 比較の基準 |
| --- | --- |
| `eq` | 同じオブジェクトか（同一性） |
| `eql` | `eq` に加えて、同じ数値・同じ文字を値で比較する |
| `equal` | リスト・文字列・ビットベクタを構造で比較する |
| `equalp` | `equal` に加えて、文字の大小・数値の型の違いを無視する |

```lisp
(eq 'a 'a)
(eq (list 1) (list 1))
(eq nil '())
(eql 1 1)
(eql 1 1.0)
(eql #\a #\a)
(eql #\a #\A)
(equal (list 1 2) (list 1 2))
(equal "abc" "ABC")
(equal #(1 2) #(1 2))
(equalp "abc" "ABC")
(equalp 1 1.0)
(equalp #(1 2) #(1 2))
(equalp #\a #\A)
```

使い分けの目安は次のとおりです。

- 数値の比較には `=` を使う。`eql` は型も見るため、整数と浮動小数を比べると `NIL` になる。
- シンボルの比較には `eq` を使う。
- 文字列やリストの内容を比べるときは `equal`（大文字小文字を区別する）か `equalp`（区別しない）。
- ハッシュテーブルの `:test` など、比較関数を渡す場面では `eq`、`eql`、`equal`、`equalp` が選べる。

### 実行結果

`examples/ch02-04-equality.lisp` の出力です。

```text
eq 'a 'a: T
eq (list 1) (list 1): NIL
eq nil '(): T
eql 1 1: T
eql 1 1.0: NIL
eql #\a #\a: T
eql #\a #\A: NIL
equal (list 1 2) (list 1 2): T
equal "abc" "ABC": NIL
equal vectors: NIL
equalp "abc" "ABC": T
equalp 1 1.0: T
equalp vectors: T
equalp #\a #\A: T
```

**Python と比べる: 等号**

```python
1 == 1.0          # True
"abc" == "ABC"   # False
[1, 2] == [1, 2]  # True
a = [1]; b = [1]; a is b  # False
```

- Python の `==` は値の比較です。`1 == 1.0` は真になります。Lisp で数値の値だけを比べるのは `=` で、`eql` は型も見るため `(eql 1 1.0)` は `NIL` です。
- 文字列やリストの内容の比較に近いのは `equal` です。大文字小文字を区別しない比較は `equalp` です。
- 同一オブジェクトかどうかの比較は、Python の `is` が Lisp の `eq` に対応します。

## 2.5 BLOCK と PROGN

`progn` は複数の式を順に評価し、最後の式の値を返します。

```lisp
(progn 1 2 3)
```

関数の本体や `if` の各節はもともと複数の式を順に評価するので、`progn` を書く場面は少なくなっています。値を返す式の中で副作用を先に済ませたいときなどに使います。

`block` は名前付きの出口を作ります。`return-from` で、その名前のブロックから抜けられます。

```lisp
(block :found
  (dolist (x '(1 2 3))
    (when (evenp x)
      (return-from :found x)))
  :not-found)
```

`block` の最後まで来たときの値は、最後の式の値です。名前を `nil` にすると `(return 値)` で抜けられるので、ループの途中で抜けるときに使われます。

### 実行結果

`examples/ch02-05-block-progn.lisp` の出力です。

```text
progn: 3
block: 2
```

## 2.6 条件分岐

もっとも基本的なのは `if` です。

```lisp
(if (> 3 2) :yes :no)
(if (> 3 5) :yes :no)
```

どちらか一方の節だけでよいときは `when` と `unless` を使います。`when` は条件が真のときだけ本体を評価し、`unless` は偽のときだけ評価します。どちらも、本体を評価しないときは `NIL` を返します。

```lisp
(when (> 3 2) (format t "yes~%"))
(unless (> 3 5) :ok)
```

複数の条件を順に試すときは `cond` を使います。最初に真になった節の本体を評価して、その値を返します。

```lisp
(let ((x 5))
  (cond
    ((< x 0) :negative)
    ((= x 0) :zero)
    (t :positive)))
```

`t` を条件にした節は、必ず最後に置く「それ以外」の条件です。`examples/ch02-06-conditionals.lisp` では、`x` に `-1`、`0`、`5` を順に渡して結果を確認しています。

値そのものを比べる分岐には `case` を使います。`case` の比較は `eql` です。

```lisp
(case 2
  (1 :one)
  (2 :two)
  (t :other))
```

型で分けるときは `typecase`、エラーにしたいときは `ecase` / `etypecase` があります。

```lisp
(typecase "abc"
  (integer :int)
  (string :string)
  (t :other))
```

> **補足** `case` は `eql` で比べるので、文字列では期待どおりに動きません。文字列で分岐したいときは `cond` と `string=` を使うか、`case` のキーに `equal` で比べる独自の仕組みを用意します。`examples/ch02-06-conditionals.lisp` では `cond` と `string=` を使っています。

### 実行結果

`examples/ch02-06-conditionals.lisp` の出力です。`when` の例では、本体の出力のあとに `when` 自体の戻り値 `NIL` が表示されます。

```text
if true: :YES
if false: :NO
yes
when: NIL
unless: :OK
cond -1: :NEGATIVE
cond 0: :ZERO
cond 5: :POSITIVE
case 2: :TWO
string= branch: :B
typecase: :STRING
```

## 2.7 まとめ

- `NIL` だけが偽。`NIL` 以外は真として扱われる。
- `and` は最初の `NIL` を、`or` は最初の非 `NIL` を返す。
- 等価性は `eq`、`eql`、`equal`、`equalp` の 4 段階で使い分ける。
- `progn` は順次評価、`block` と `return-from` は名前付きの脱出。
- 分岐は `if`、`when`、`unless`、`cond`、`case`、`typecase`。

## 2.8 演習

1. `(equalp "LISP" "lisp")` と `(equal "LISP" "lisp")` の結果を予想し、SBCL で確かめよ。
2. 数値を受け取り、正・負・ゼロを返す関数を `cond` で書け。
3. `block` と `return-from` を使い、リストの中で最初の偶数を返す関数を書け。
