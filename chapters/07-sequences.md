---
type: Chapter
title: シーケンス
description: 配列、シーケンス操作、キーワード引数（ドラフト）
tags:
  - common-lisp
  - basics
status: draft
---

# 第7章 シーケンス

この章はドラフトです。配列の作り方と、リスト・ベクタに共通する「シーケンス」の操作を扱います。

## 7.1 配列

配列（array）は、添字で要素を取り出すデータ構造です。次元は 1 つ以上あります。1 次元の配列をベクタ（vector）と呼びます。

```lisp
(make-array 3)                       ; => #(0 0 0) のような初期化されていない配列
(make-array 3 :initial-element 0)    ; => #(0 0 0)
(vector 1 2 3)                       ; => #(1 2 3)
```

要素には `aref` でアクセスします。

```lisp
(let ((v (vector 10 20 30)))
  (aref v 1))                        ; => 20
```

`setf` と組み合わせて書き換えられます。

```lisp
(let ((v (vector 1 2 3)))
  (setf (aref v 1) 20)
  v)                                 ; => #(1 20 3)
```

2 次元の配列も作れます。

```lisp
(let ((m (make-array '(2 3) :initial-element 0)))
  (setf (aref m 0 1) 5)
  (aref m 0 1))                      ; => 5
```

文字列は文字のベクタです（第1章）。文字列に `aref` を使うと文字が返ります。

```lisp
(aref "abc" 1)                       ; => #\b
```

配列には `fill-pointer` や adjustable の指定があります。要素数が変わるベクタを作りたいときは、`make-array` に `:fill-pointer 0` と `:adjustable t` を渡します。`vector-push-extend` で末尾に要素を追加できます。

```lisp
(let ((v (make-array 0 :fill-pointer 0 :adjustable t)))
  (vector-push-extend 1 v)
  (vector-push-extend 2 v)
  v)                                 ; => #(1 2)
```

## 7.2 シーケンス操作

リストとベクタをまとめて「シーケンス」と呼びます。シーケンスを扱う関数は、どちらにも使えます。

| 関数 | 内容 |
| --- | --- |
| `length` | 要素数 |
| `elt` | 添字で要素を取り出す |
| `subseq` | 一部を取り出す（終端は含まない） |
| `find` / `position` | 要素を探す |
| `count` | 一致する要素を数える |
| `remove` / `delete` | 一致する要素を除く（`remove` は新しい列、`delete` は破壊的） |
| `reverse` | 逆順にする |
| `concatenate` | つなぐ（結果の型を指定する） |
| `map` | 結果の型を指定して、各要素に関数を適用する |
| `reduce` | 2 引数の関数で要素をまとめる |
| `every` / `some` | すべて満たすか／どれか満たすか |

```lisp
(subseq "abcdef" 1 4)                    ; => "bcd"
(position 2 '(1 2 3))                    ; => 1
(count #\a "banana")                     ; => 3
(remove 2 '(1 2 3 2))                    ; => (1 3)
(concatenate 'string "foo" "bar")        ; => "foobar"
(concatenate 'list '(1 2) '(3 4))        ; => (1 2 3 4)
(map 'list #'1+ '(1 2 3))                ; => (2 3 4)
(reduce #'+ #(1 2 3 4))                  ; => 10
```

`subseq` の第 2 引数は開始位置、第 3 引数は終端です。終端の位置の要素は含みません。

引数に `:start`、`:end`、`:test`、`:key`、`:from-end` などを渡せます。これは次の節のキーワード引数を使った指定です。

```lisp
(subseq "abcdef" 2)                      ; => "cdef"
(count #\a "banana" :start 2)            ; => 2
(find 4 '(1 2 3 4) :test #'=)            ; => 4
(position "b" '("a" "b" "c") :test #'equal)  ; => 1
```

> **補足** `elt` や `nth` はリストでは先頭から順にたどるので、要素が後ろほど遅くなります。添字で頻繁にアクセスしたいときはベクタを使います。要素の追加や先頭への挿入が多いときはリストが向いています。

## 7.3 キーワード引数

関数を呼ぶときに、引数名をキーワードで指定する方法をキーワード引数（keyword arguments）と呼びます。自分で関数を書くときは `&key` を使います（第5章）。

```lisp
(defun greet (name &key (greeting "Hello") punctuation)
  (format nil "~A, ~A~A" greeting name (or punctuation "!")))

(greet "Lisp")                       ; => "Hello, Lisp!"
(greet "Lisp" :greeting "Hi")        ; => "Hi, Lisp!"
```

ライブラリの関数では、キーワード引数で動作を細かく指定できるものが多くあります。

```lisp
(subseq "abcdef" :start 1 :end 4)     ; => "bcd"
(remove 2 '(1 2 3 2) :count 1)        ; => (1 3 2)
(find-if #'evenp '(1 3 4 6))          ; => 4
(sort (list "b" "a" "c") #'string<)   ; => ("a" "b" "c")
```

キーワード引数は、位置で覚えなくてよい反面、名前を間違えてもエラーにならない（知らないキーワードを無視する）点に注意します。知らないキーワードを拒否させたいときは、関数側で `&allow-other-keys` を使わずに `&key` を指定します。標準の関数では、`:allow-other-keys` で制御するものもあります。

## 7.4 まとめ

- 配列は `make-array` で作り、`aref` でアクセスする。1 次元配列がベクタ。
- 文字列は文字のベクタである。
- リストとベクタはシーケンスとして共通の関数で扱える。
- シーケンス関数は `:start`、`:end`、`:test`、`:key` などのキーワード引数を受け取る。

## 7.5 演習

1. `make-array` で 3×3 の配列を作り、対角要素に 1 を入れよ。
2. ベクタ `#(5 1 4 2 3)` を `sort` で昇順に並べ替えよ。
3. `remove-if-not` と `:start` を使い、「banana」の 2 文字目以降から母音だけを取り出せ。
4. `&key` を使い、`:width` と `:height` を受け取って面積を返す関数を書け。
