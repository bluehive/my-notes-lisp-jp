---
type: Chapter
title: リスト
description: コンスセル、リスト操作、PUSH と POP、連想リスト（ドラフト）
tags:
  - common-lisp
  - basics
status: draft
---

# 第6章 リスト

この章はドラフトです。Common Lisp のリストは、コンスセル（cons cell）をつないだ構造です。リストの組み立て方と操作を扱います。

## 6.1 CONS、CAR、CDR

`cons` は 2 つの値からコンスセルを作ります。

```lisp
(cons 1 2)              ; => (1 . 2)
```

2 つの値をドットで区切った表記を、ドット対（dotted pair）と呼びます。リストは、コンスセルの `cdr` に次のコンスセルをつなぎ、最後の `cdr` を `NIL` にしたものです。

```lisp
(cons 1 (cons 2 (cons 3 nil)))    ; => (1 2 3)
```

`car` はコンスセルの 1 つ目の値、`cdr` は 2 つ目の値を取り出します。

```lisp
(car '(1 2 3))          ; => 1
(cdr '(1 2 3))          ; => (2 3)
(car nil)               ; => NIL
(cdr nil)               ; => NIL
(car (cdr '(1 2 3)))    ; => 2
```

リストの終端は `NIL` なので、`cdr` をたどって `NIL` になったときが最後です。

> **補足** `car` と `cdr` を組み合わせた `cadr`、`cddr`、`caddr` なども標準にあります。`(cadr x)` は `(car (cdr x))` の意味です。読みにくくなるので、2 段までを目安に使います。

## 6.2 リスト操作

よく使うリスト操作をまとめます。

| 関数 | 内容 | 例 |
| --- | --- | --- |
| `list` | 引数からリストを作る | `(list 1 2 3)` → `(1 2 3)` |
| `length` | 要素数を返す | `(length '(a b c))` → `3` |
| `append` | リストをつなぐ | `(append '(1 2) '(3 4))` → `(1 2 3 4)` |
| `nth` | N 番目の要素を返す（0 始まり） | `(nth 1 '(a b c))` → `B` |
| `nthcdr` | N 個先の `cdr` を返す | `(nthcdr 1 '(a b c))` → `(B C)` |
| `last` | 最後のコンスセルを返す | `(last '(1 2 3))` → `(3)` |
| `member` | 要素を含む部分リストを返す | `(member 2 '(1 2 3))` → `(2 3)` |
| `list-length` | リストの長さ。循環を検出できる | `(list-length '(a b))` → `2` |

`member` は既定で `eql` を使って比べます。文字列などで探すときは `:test` を指定します。

```lisp
(member 2 '(1 2 3))                     ; => (2 3)
(member "b" '("a" "b") :test #'equal)   ; => ("b")
```

`append` は元のリストを変更しません。`nconc` は後ろのリストをつなぐ破壊的な版で、元の構造を書き換えます。違いを意識して使い分けます。

## 6.3 PUSH、POP、REVERSE

リストの先頭への追加は `push`、先頭からの取り出しは `pop` です。どちらも変数の値を更新します。

```lisp
(let ((stack (list)))
  (push 1 stack)
  (push 2 stack)
  (pop stack))            ; => 2、stack は (1) になる
```

`push` は新しいリストを返し、同時に変数の値を更新します。`pop` は取り出した要素を返し、変数の値からはその要素を除きます。どちらも変数だけでなく、`getf` などの場所にも使えます。

`reverse` はリストを逆順にした新しいリストを返します。

```lisp
(reverse '(1 2 3))        ; => (3 2 1)
```

`nreverse` は元のリストを書き換えて逆順にします（破壊的）。元のリストがほかから参照されているときは `nreverse` を使わず、`reverse` を使います。

```lisp
(let ((x (list 1 2 3)))
  (nreverse x)
  x)                      ; => (3 2 1)
```

## 6.4 連想リスト（Association List）

連想リスト（alist）は、キーと値の組をリストにしたものです。`assoc` でキーから組を探します。

```lisp
(defparameter *ages*
  '((:alice . 30)
    (:bob . 25)
    (:carol . 35)))

(assoc :bob *ages*)       ; => (:BOB . 25)
(cdr (assoc :bob *ages*)) ; => 25
(assoc :dave *ages*)      ; => NIL
```

組は `(:key . value)` のドット対でも、`(:key value)` の 2 要素リストでも構いません。`assoc` は既定で `eql` で比べるので、文字列のキーには `:test #'equal` を付けます。

```lisp
(assoc "b" '(("a" . 1) ("b" . 2)) :test #'equal)   ; => ("b" . 2)
```

連想リストに組を追加するには `acons` を使います。

```lisp
(acons :dave 40 *ages*)   ; => ((:DAVE . 40) (:ALICE . 30) ...)
```

`assoc` は先頭から順に探すので、要素が多いと遅くなります。キーが多く、頻繁に引くときはハッシュテーブル（第8章）を使います。連想リストは、項目が少なく、順番を保ちたい場合に向いています。

> **補足** 連想リストと似た構造にプロパティリスト（plist）があります。plist は `(:key1 val1 :key2 val2 ...)` の形で、`getf` で値を取り出します。1 つのシンボルに属性を持たせるなど、用途で使い分けます。

## 6.5 まとめ

- リストはコンスセルを `cdr` でつないだ構造。終端は `NIL`。
- `car` と `cdr` で先頭の要素と残りを取り出す。
- `push` / `pop` は変数の値を更新する。`reverse` は非破壊的、`nreverse` は破壊的。
- 連想リストは `assoc` で引く。文字列のキーには `:test #'equal`。

## 6.6 演習

1. `cons` と `list` を使って、`(1 2 . 3)` と同じ形を作れ。
2. リストを受け取り、要素の順序を反転した新しいリストを返す関数を `reverse` で書け。
3. 文字列をキーとする連想リストを作り、`assoc` で値を引け。
4. `push` と `pop` で、リストをスタックとして使う例を書け。
