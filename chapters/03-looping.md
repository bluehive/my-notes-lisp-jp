---
type: Chapter
title: 反復処理
description: DOLIST、DOTIMES、DO、LOOP による繰り返し（ドラフト）
tags:
  - common-lisp
  - basics
status: draft
---

# 第3章 反復処理

この章はドラフトです。Common Lisp の繰り返しには、単純な `dolist` と `dotimes`、汎用の `do`、多機能な `loop` があります。

## 3.1 DOLIST と DOTIMES

### DOLIST

`dolist` はリストの要素を順に取り出して、本体を繰り返します。

```lisp
(dolist (x '(1 2 3))
  (format t "~A " (* x x)))
```

出力は `1 4 9 ` です。`dolist` の値は、既定で `NIL` です。最後に結果の式を書くと、それを返します。

```lisp
(dolist (x '(1 2 3) :done)
  (format t "~A " x))    ; 出力のあと :DONE
```

`return` を使うと途中で抜けられます。

```lisp
(dolist (x '(1 2 3 4))
  (when (evenp x)
    (return x)))          ; => 2
```

### DOTIMES

`dotimes` は回数を指定して繰り返します。変数には 0 から数え始め、指定した数は含みません。

```lisp
(dotimes (i 3)
  (format t "~A " i))     ; 出力は 0 1 2
```

`dotimes` も既定の値は `NIL` です。`(変数 回数 結果)` の 3 番目に結果の式を置くと、繰り返しのあとにその値を返します。

```lisp
(let ((sum 0))
  (dotimes (i 5 sum)
    (incf sum i)))      ; => 10
```

ここで `i` は 0 から 4 まで動き、合計は 0+1+2+3+4 で 10 になります。

## 3.2 DO

`do` は、変数の初期値・更新式・終了条件を 1 か所にまとめる汎用の繰り返しです。

```lisp
(do ((i 0 (1+ i))          ; 変数、初期値、更新式
     (sum 0 (+ sum i)))    ; 変数、初期値、更新式
    ((= i 5) sum)          ; 終了条件と結果
  (format t "i=~A~%" i))   ; 本体
```

この例では、`i` が 5 に達したときに `sum` を返します。結果は `10` です。

各部の意味は次のとおりです。

- 変数の並び: `(変数 初期値 更新式)` の形。更新式は省略できる。
- 終了条件: `(条件 結果...)`。条件が真になったら、結果を評価して返す。結果が省略されると `NIL`。
- 本体: 繰り返す処理。省略できる。

更新式は、すべての変数の分を評価してから各変数に代入されます（`let` の並行束縛と同様）。たとえば `(do ((a 1 b) (b 2 a)) ...)` のように、互いの更新式から元の値を見られます。この性質を使うと、2 つの変数を入れ替える処理を 1 つの更新式で書けます。

`do` は `dolist` や `dotimes` で書けない、複数の変数を同時に更新する処理に向いています。

## 3.3 LOOP

`loop` はマクロで、書き方に 2 種類あります。

### 単純な loop

本体をずっと繰り返します。抜けるときは `return` を書きます。

```lisp
(let ((i 0))
  (loop
    (incf i)
    (when (= i 3)
      (return i))))        ; => 3
```

### 拡張 loop

`for`、`in`、`collect` などの節を並べて、繰り返しの条件と結果を英語のように書きます。

```lisp
(loop for x in '(1 2 3)
      collect (* x 2))     ; => (2 4 6)

(loop for i from 1 to 5
      sum i)               ; => 15
```

よく使う節は次のとおりです。

| 節 | 意味 |
| --- | --- |
| `for x in リスト` | リストの要素を順に取り出す |
| `for x across ベクタ` | ベクタの要素を順に取り出す |
| `for i from 1 to 5` | 数値を増やしながら繰り返す |
| `repeat n` | n 回繰り返す |
| `while 条件` | 条件が真の間繰り返す |
| `until 条件` | 条件が真になるまで繰り返す |
| `when 条件 collect ...` | 条件が真のときだけ集める |
| `collect` | 結果をリストにする |
| `sum` / `maximize` / `minimize` | 合計・最大・最小を求める |
| `do` | 副作用を実行する |

> `loop` は Common Lisp の標準仕様の一部ですが、独自の構文が多く、他のマクロに比べて覚えることが多い機能です。まずは `for ... in`、`for ... from ... to`、`collect`、`sum`、`do` の 5 つから使うのが無理のない進め方です。

## 3.4 繰り返しの値を返す

`dolist`、`dotimes`、`do`、`loop` は、どれも `NIL` を暗黙のブロック名にして囲んでいます。そのため、途中で抜けるときに `return` が使えます。

```lisp
(loop for x in '(1 3 4 5)
      when (evenp x)
        return x)        ; => 4
```

`return` は、もっとも近い `nil` という名前の `block` から抜ける操作です（第2章の `block` を参照）。繰り返し自身が内側に暗黙の `block nil` を作るので、外側に `block nil` があっても、`return` はまずその内側の繰り返しから抜けます。外側のブロックまで一度に抜けたいときは、名前付きの `block` と `return-from` を使います。

## 3.5 まとめ

- `dolist` はリスト、`dotimes` は回数の繰り返し。
- `do` は変数の初期値・更新・終了条件を 1 か所に書く。
- `loop` には単純な形と拡張した形がある。
- 繰り返しは暗黙に `block nil` で囲まれるので、`return` で抜けられる。

## 3.6 演習

1. `dolist` でリストの合計を求めよ（`reduce` を使わずに）。
2. `dotimes` で 1 から 10 までの二乗を表示せよ。
3. `loop` で 1 から 100 までの偶数の合計を求めよ。
4. リストの中で最初の負の数を返す関数を、`dolist` と `return` で書け。
