---
type: Chapter
title: 関数の応用
description: LAMBDA、関数の引数、複数値、APPLY と FUNCALL、高階関数（ドラフト）
tags:
  - common-lisp
  - basics
status: draft
---

# 第5章 関数の応用

この章はドラフトです。関数を値として扱う方法と、引数の書き方、複数の値を返す仕組みを扱います。

コード例は `examples/` のファイルに分離してあり、実行結果は SBCL 2.2.9 で確認したものです。

## 5.1 LAMBDA

関数に名前を付けずに、その場で作ることができます。

```lisp
(funcall (lambda (x) (* x x)) 7)     ; => 49
```

`lambda` の式を評価すると、関数オブジェクトが返ります。`lambda` はマクロで、`(lambda ...)` を `(function (lambda ...))` に展開するためです。そのまま `funcall` に渡すこともできます。

```lisp
(lambda (x) x)                ; 評価すると関数オブジェクト（#<FUNCTION ...>）
#'(lambda (x) x)              ; 同じく関数オブジェクト
(function (lambda (x) x))     ; 同上
```

`#'` は `function` 特殊オペレータの省略形です。`#'(lambda (x) x)` のように lambda 式の前にも付けられます。名前のある関数を関数オブジェクトとして取り出すときも `#'` を使います（例: `#'+`）。

変数と関数の名前空間が分かれているため、関数オブジェクトを入れた変数 `f` を `(f 1 2)` と呼ぶことはできません。`(funcall f 1 2)` と書きます（5.4 節）。Python との大きな違いです。

引数を取らない関数もあります。

```lisp
(funcall (lambda () :hello))          ; => :HELLO
```

## 5.2 関数の引数

`defun` や `lambda` の引数リストには、順に次の指定を書けます。

| 指定 | 意味 |
| --- | --- |
| `x` | 必須引数 |
| `&optional x` | 省略できる引数 |
| `&rest args` | 残りの引数をリストで受け取る |
| `&key x` | キーワード引数 |
| `&key x &allow-other-keys` | 知らないキーワード引数を許す（`&key` の後にだけ書ける） |

このほかに `&aux` がありますが、ここでは扱いません。

### 省略可能な引数

```lisp
(defun greet (name &optional (greeting "Hello"))
  (format nil "~A, ~A!" greeting name))

(greet "Lisp")                ; => "Hello, Lisp!"
(greet "Lisp" "Hi")           ; => "Hi, Lisp!"
```

省略されたかどうかも受け取れます。`&optional` の 3 番目に置く変数に、真偽値が入ります。

```lisp
(defun greet2 (name &optional (greeting "Hello" greeting-p))
  (if greeting-p
      (format nil "~A, ~A!" greeting name)
      (format nil "Hello, ~A! (default)" name)))

(greet2 "Lisp")              ; => "Hello, Lisp! (default)"
(greet2 "Lisp" "Hello")      ; => "Hello, Lisp!"（明示的に渡したので greeting-p は真）
```

### &rest と &key

`&rest` は、残りの引数をまとめてリストで受け取ります。

```lisp
(defun my-list (&rest items)
  items)

(my-list 1 2 3)               ; => (1 2 3)
```

`&key` は、キーワードで指定する引数です。`:` で始まる名前（キーワード）を付けて呼びます。

```lisp
(defun make-range (&key (start 0) (end 10) (step 1))
  (loop for i from start below end by step collect i))

(make-range)                       ; => (0 1 2 3 4 5 6 7 8 9)
(make-range :start 2 :end 5)       ; => (2 3 4)
```

`&key` の引数は `:key` の形で指定するので、呼び出す側で意味が分かりやすいのが利点です。`&rest` と `&key` を組み合わせることもできます。

> **補足** キーワード引数は、関数の引数リストの中で `&key` より後に置きます。`&optional` と `&key` を同時に使う場合は `&optional` を先に書きますが、キーワードに見える引数もまず `&optional` に位置で消費される点に注意します。`&rest` と `&key` を組み合わせると、`&rest` のリストにはキーワードの組も入ります。同じキーワードを重複して渡した場合は、左側の値が使われます。

## 5.3 複数値（Multiple Values）

`floor` のように、1 つの式から複数の値を返す関数があります。

```lisp
(floor 7 2)               ; => 3 と 1 の2値（REPL では両方表示される）
(multiple-value-list (floor 7 2))     ; => (3 1)
```

普通の式の位置では、最初の値だけが使われます。複数の値を受け取るには `multiple-value-bind` を使います。

```lisp
(multiple-value-bind (q r) (floor 7 2)
  (format nil "q=~A r=~A" q r))       ; => "q=3 r=1"
```

`values` で自分で複数の値を返せます。

```lisp
(defun divmod (a b)
  (values (floor a b) (mod a b)))

(multiple-value-bind (q r) (divmod 17 5)
  (list q r))              ; => (3 2)
```

主な関連するものは次のとおりです（`multiple-value-bind` と `nth-value` はマクロ、`multiple-value-call` は特殊オペレータです）。

- `values`: 複数の値を返す。
- `multiple-value-bind`: 複数の値を受け取る。
- `multiple-value-list`: 複数の値をリストにする。
- `nth-value`: N 番目の値だけを取り出す（0 始まり）。
- `multiple-value-call`: 複数の値をまとめて別の関数に渡す。

`multiple-value-bind` で受け取らなかった値は捨てられ、足りない値は `NIL` に束縛されます。1 つだけ受け取りたいときは `nth-value` を使うと読みやすくなります。`(values)` は値が 0 個で、通常の式の位置では `NIL` として扱われます。

## 5.4 APPLY と FUNCALL

関数を呼ぶには、通常は `(関数 引数...)` と書きます。関数オブジェクトを変数に入れて呼ぶときは `funcall` を使います。

```lisp
(let ((f #'list))
  (funcall f 1 2 3))      ; => (1 2 3)
```

`apply` は、最後の引数をリストとして受け取り、残りを個別の引数として渡します。

```lisp
(apply #'+ '(1 2 3))          ; => 6
(apply #'+ 1 2 '(3 4))        ; => 10
```

`funcall` と `apply` の違いは、引数の渡し方です。

| 関数 | 引数の渡し方 |
| --- | --- |
| `funcall` | 個別の引数として渡す |
| `apply` | 最後に渡したリストを、引数の並びに展開する |

リストを引数として渡したい場面（例: `(apply #'max numbers)`）では `apply` を使います。どちらも関数オブジェクトのほかに、関数名のシンボルも受け取ります（`(funcall '+ 1 2)`）。`apply` の最後の引数は真のリストでなければなりません。

## 5.5 高階関数（MAPCAR など）

関数を引数として受け取る関数を高階関数（higher-order function）と呼びます。関数を返す関数も高階関数に含まれますが、ここでは引数として受け取る側を中心に扱います。

### MAPCAR と MAPC

`mapcar` は、リストの各要素に関数を適用して、結果のリストを返します。

```lisp
(mapcar #'1+ '(1 2 3))            ; => (2 3 4)
(mapcar #'* '(1 2 3) '(10 20 30)) ; => (10 40 90)
```

複数のリストを渡すと、同じ位置の要素を順に組み合わせます。長さが違う場合は、もっとも短いリストで止まります。`mapc` は `mapcar` と同じく関数を適用しますが、写した結果のリストは捨て、第1引数のリストをそのまま返します。副作用のためだけに使うときに使います。

### その他の高階関数

| 関数 | 内容 |
| --- | --- |
| `remove-if` / `remove-if-not` | 条件に合う（合わない）要素を取り除く |
| `reduce` | 2 引数の関数で要素を順にまとめる（空列では `:initial-value` の指定が安全） |
| `sort` | 比較関数で並べ替える（破壊的） |
| `every` / `some` | すべて満たすか／どれか満たすか（`some` は述語が返した非 `NIL` の値をそのまま返す） |
| `find-if` | 条件を満たす最初の要素を返す |
| `map` | 結果の型を指定して、シーケンスに関数を適用する |

```lisp
(remove-if-not #'evenp '(1 2 3 4 5 6))     ; => (2 4 6)
(reduce #'+ '(1 2 3 4))                    ; => 10
(sort (list 3 1 2) #'<)                    ; => (1 2 3)
(some #'evenp '(1 3 4))                    ; => T
(every #'evenp '(2 4 6))                   ; => T
```

`sort` は引数のリストを破壊的に並べ替えます。元のリストを残したいときは `copy-seq` で複製してから渡します。並べ替え後の先頭は戻り値で受け取る必要があります。`(sort xs #'<)` と書いて戻り値を捨てると、`xs` が古い先頭を指したままになることがあります。また `find-if` が `NIL` を返したときは、見つからなかったのか、`NIL` の要素が見つかったのか区別できません。

## 5.6 まとめ

- `lambda` で名前のない関数を作れる。`(lambda ...)` は評価すると関数オブジェクトになる。`#'` は `function` の省略形。
- 引数は `&optional`、`&rest`、`&key` で柔軟に書ける。
- 複数の値は `values` で返し、`multiple-value-bind` で受け取る。
- 関数オブジェクトを呼ぶときは `funcall`、リストを引数に展開するなら `apply`。
- `mapcar`、`reduce`、`remove-if` などの高階関数で、処理を関数として渡す。

## 5.7 演習

1. `lambda` と `mapcar` を使い、リストの各要素を 2 倍する式を書け。
2. `&key` を使い、名前と年齢を受け取って文字列を返す関数を書け。
3. `multiple-value-bind` で `(floor 10 3)` の商と余りを受け取り、表示せよ。
4. `apply` を使い、リストの最大値を求める式を書け。
