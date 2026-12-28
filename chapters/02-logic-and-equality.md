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

コード例は `examples/` のファイルに分離してあり、実行結果は SBCL 2.2.9 で確認したものです。

## 2.1 型判定

値がどの型か調べるには、型述語（type predicate）を使います。型述語の多くは名前の終わりに `p` が付きますが、`null` のように付かないものもあります。

| 関数 | 真になる値 |
| --- | --- |
| `integerp` | 整数 |
| `numberp` | 数値全般（整数・有理数・浮動小数・複素数） |
| `stringp` | 文字列 |
| `symbolp` | シンボル |
| `consp` | コンスセル（空でないリストやドット対 `(1 . 2)` など） |
| `listp` | リスト（`NIL` を含む） |
| `null` | `NIL` |
| `characterp` | 文字 |
| `vectorp` | ベクタ |
| `functionp` | 関数 |

```lisp
(integerp 3)      ; => T
(integerp "3")    ; => NIL
(numberp 3/2)     ; => T
(stringp "abc")   ; => T
(consp '(1 2))    ; => T
(consp nil)       ; => NIL
(null nil)        ; => T
```

任意の型を指定して調べる `typep` もあります。

```lisp
(typep 3 'integer)        ; => T
(typep 3.0 'integer)      ; => NIL
(typep "abc" '(or string symbol))  ; => T
```

`listp` が `NIL` にも真を返す点に注意します。空でないリストだけを調べたいときは `consp` を使います。なお、文字列は文字のベクタなので `(vectorp "abc")` は `T` です。また `functionp` は関数オブジェクトを調べるもので、関数名のシンボルでは真になりません。`(functionp 'car)` は `NIL`、`(functionp #'car)` は `T` です。

## 2.2 NIL と T

`NIL` は「偽」と「空リスト」の両方を表す特別なシンボルです。

```lisp
(eq nil '())      ; => T
(listp nil)       ; => T
```

`T` は「真」を表すシンボルです。ただし、Common Lisp の条件判断は `T` かどうかではなく、`NIL` かどうかで決まります。`NIL` 以外の値はすべて真として扱われます（一般化された真偽値、generalized boolean）。

```lisp
(if 0 :true :false)       ; => :TRUE
(if "" :true :false)      ; => :TRUE
(if nil :true :false)     ; => :FALSE
```

> **補足** Python では `0` や空文字列が偽ですが、Common Lisp では真です。空リスト（`NIL`）だけが偽です。この違いは、既存のコードを読むときに迷いやすいところです。

## 2.3 AND と OR

`and` は左から順に評価し、最初の `NIL` の値を返します。すべて真なら、最後の値が結果になります。

```lisp
(and)             ; => T
(and 1 2 3)       ; => 3
(and 1 nil 3)     ; => NIL
```

`or` は、最初に真になった値を返します。すべて偽なら `NIL` です。

```lisp
(or)              ; => NIL
(or nil 2 3)      ; => 2
(or nil nil)      ; => NIL
```

どちらも途中で結果が決まった時点で残りの引数を評価しません（短絡評価）。`and` と `or` は関数ではなくマクロなので、`#'and` のように関数として渡すことはできません。`not` は `NIL` なら `T`、それ以外は `NIL` を返します。

## 2.4 等価性: EQ、EQL、EQUAL、EQUALP

「等しい」の意味は 1 つではありません。用途に応じて 4 つの関数を使い分けます。

| 関数 | 比較の基準 |
| --- | --- |
| `eq` | 同じオブジェクトか（同一性） |
| `eql` | `eq` に加えて、同じ型で同じ値の数値・同じ文字を値で比較する |
| `equal` | リスト・文字列・ビットベクタを構造で比較する |
| `equalp` | `equal` より緩く、文字の大小・数値の型の違いを無視し、一般の配列・構造体・ハッシュテーブルも再帰的に比較する |

```lisp
(eq 'a 'a)                  ; => T
(eq (list 1) (list 1))      ; => NIL
(eq nil '())                ; => T

(eql 1 1)                   ; => T
(eql 1 1.0)                 ; => NIL
(eql #\a #\a)               ; => T
(eql #\a #\A)               ; => NIL

(equal (list 1 2) (list 1 2))   ; => T
(equal "abc" "ABC")             ; => NIL
(equal #(1 2) #(1 2))           ; => NIL

(equalp "abc" "ABC")        ; => T
(equalp 1 1.0)              ; => T
(equalp #(1 2) #(1 2))      ; => T
(equalp #\a #\A)            ; => T
```

使い分けの目安は次のとおりです。

- 数値の比較には `=` を使う。`eql` は型も見るため、整数と浮動小数を比べると `NIL` になる。
- シンボルの比較には `eq` を使う。数値や文字に対する `eq` の結果は処理系依存なので、数値には `=`、文字には `char=` を使う。
- 文字列やリストの内容を比べるときは `equal`（大文字小文字を区別する）か `equalp`（区別しない）。
- ハッシュテーブルの `:test` など、比較関数を渡す場面では `eq`、`eql`、`equal`、`equalp` が選べる。

## 2.5 BLOCK と PROGN

`progn` は複数の式を順に評価し、最後の式の値を返します。

```lisp
(progn 1 2 3)     ; => 3
```

関数の本体や `when`、`cond` の各節はもともと複数の式を順に評価するので、`progn` を書く場面は少なくなっています。ただし `if` の then 節と else 節はそれぞれ 1 つの式だけなので、そこで複数の式を実行したいときが `progn` の典型的な用途です。

`block` は名前付きの出口を作ります。`return-from` で、その名前のブロックから抜けられます。

```lisp
(block found
  (dolist (x '(1 2 3))
    (when (evenp x)
      (return-from found x)))
  :not-found)        ; => 2
```

`block` の最後まで来たときの値は、最後の式の値です。ブロック名は評価されません。名前を `nil` にすると `(return 値)` で抜けられるので、ループの途中で抜けるときに使われます。抜けられるのは字句的に囲んでいるブロックだけです。内側で定義した関数の中から、外側のブロックへ `return-from` することはできません。

## 2.6 条件分岐

もっとも基本的なのは `if` です。

```lisp
(if (> 3 2) :yes :no)     ; => :YES
(if (> 3 5) :yes :no)     ; => :NO
```

どちらか一方の節だけでよいときは `when` と `unless` を使います。`when` は条件が真のときだけ本体を評価し、`unless` は偽のときだけ評価します。どちらも、本体を評価しないときは `NIL` を返します。

```lisp
(when (> 3 2) (format t "yes~%"))    ; 出力して NIL を返す
(unless (> 3 5) :ok)                 ; => :OK
```

複数の条件を順に試すときは `cond` を使います。最初に真になった節の本体を評価して、その値を返します。

```lisp
(defun sign (x)
  (cond
    ((< x 0) :negative)
    ((= x 0) :zero)
    (t :positive)))

(sign -3)                 ; => :NEGATIVE
```

`t` を条件にした節は「それ以外」の条件です。途中に置くこともできますが、それ以降の節には到達しないので、慣習として最後に置きます。節に本体がない場合は、条件式の値そのものが返ります。`if` で else 節を省略し、条件が偽なら `NIL` が返ります。

値そのものを比べる分岐には `case` を使います。`case` の比較は `eql` です。キーは評価されません。`((1 2) :small)` のようにリストで書くと「1 または 2」という意味で、リストそのものをキーにしているのではありません。

```lisp
(case 2
  (1 :one)
  (2 :two)
  (t :other))       ; => :TWO
```

型で分けるときは `typecase`、エラーにしたいときは `ecase` / `etypecase` があります。`typecase` でどの型にも合わなければ `NIL` が返ります。判定は上から順に行われるので、`integer` と `number` のように重なる型では順序が重要です。

```lisp
(typecase "abc"
  (integer :int)
  (string :string)
  (t :other))       ; => :STRING
```

> **補足** `case` は `eql` で比べるので、文字列では期待どおりに動きません。標準の `case` には比較方法を指定する手段がないため、文字列で分岐したいときは `cond` と `string=` を使います。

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
