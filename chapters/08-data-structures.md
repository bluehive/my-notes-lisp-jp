---
type: Chapter
title: データ構造
description: ハッシュテーブル、構造体、CLOS（ドラフト）
tags:
  - common-lisp
  - basics
status: draft
---

# 第8章 データ構造

この章はドラフトです。キーで値を引くハッシュテーブル、名前付きのレコードを作る構造体、クラスとメソッドを扱う CLOS を説明します。

## 8.1 ハッシュテーブル

ハッシュテーブル（hash table）は、キーから値をすばやく引くためのデータ構造です。`make-hash-table` で作ります。

```lisp
(defparameter *table* (make-hash-table :test #'equal))

(setf (gethash "apple" *table*) 3)
(gethash "apple" *table*)        ; => 3, T
```

`gethash` は 2 つの値を返します。1 つ目は値、2 つ目はキーが登録されているかを表す真偽値です。

```lisp
(gethash "banana" *table*)       ; => NIL, NIL
```

値が `NIL` のキーと、登録されていないキーを区別したいときは、2 番目の値を見ます。

```lisp
(setf (gethash "empty" *table*) nil)
(gethash "empty" *table*)        ; => NIL, T
```

`:test` には比較の方法を指定します。既定は `eql` です。

| `:test` | 向くキー |
| --- | --- |
| `eq` | シンボル（同一性） |
| `eql` | 数値・文字・シンボル（既定） |
| `equal` | 文字列・リスト |
| `equalp` | 大文字小文字を無視した文字列など |

文字列をキーにしたいときに既定の `eql` のままでは引けないので、`:test #'equal` を指定します。

その他の操作:

```lisp
(gethash "apple" *table*)        ; 取得
(remhash "apple" *table*)        ; 削除（削除できたら T）
(clrhash *table*)                ; すべて削除
(hash-table-count *table*)       ; 登録数
(maphash (lambda (k v) (format t "~A=~A~%" k v)) *table*)  ; 全要素を走査
```

`maphash` は要素を順に処理しますが、順序は保証されません。

## 8.2 構造体

構造体（structure）は、決まった名前のスロット（項目）を持つ型です。`defstruct` で定義します。

```lisp
(defstruct point
  x
  y)

(make-point :x 1 :y 2)           ; => #S(POINT :X 1 :Y 2)
(point-p (make-point :x 1 :y 2)) ; => T
(point-x (make-point :x 1 :y 2)) ; => 1
```

`defstruct` は、定義した名前から次の関数を自動で作ります。

| 関数 | 内容 |
| --- | --- |
| `make-point` | コンストラクタ。キーワードでスロットを指定する |
| `point-p` | 型を調べる述語 |
| `copy-point` | 複製を作る |
| `point-x`、`point-y` | スロットの取り出し（`setf` で書き換えもできる） |

スロットには既定値を指定できます。

```lisp
(defstruct point
  (x 0)
  (y 0))

(make-point)                     ; => #S(POINT :X 0 :Y 0)
```

`(setf (point-x p) 10)` でスロットを書き換えられます。構造体は `defstruct` の定義を変更すると、既存のインスタンスと整合しなくなる点に注意します。

## 8.3 CLOS

CLOS（Common Lisp Object System）は、Common Lisp のオブジェクトシステムです。クラスを `defclass` で定義し、インスタンスを `make-instance` で作ります。

### クラスとインスタンス

```lisp
(defclass person ()
  ((name :initarg :name
         :accessor name)
   (age  :initarg :age
         :initform 0
         :accessor age)))

(defparameter *p* (make-instance 'person :name "Alice" :age 30))
(name *p*)                       ; => "Alice"
(age *p*)                        ; => 30
```

スロットの指定子には次のようなものがあります。

| 指定子 | 役割 |
| --- | --- |
| `:initarg` | `make-instance` で値を受け取るキーワード |
| `:initform` | 指定がなければ入る既定値（式として評価される） |
| `:accessor` | 読み出しと書き込みの関数を自動で作る |
| `:reader` / `:writer` | 読み出し・書き込みを別々に定義する |
| `:type` | スロットの型の宣言（処理系による） |
| `:documentation` | スロットの説明 |

`slot-value` でスロットを直接読み書きすることもできますが、`:accessor` の関数を使うほうが読みやすくなります。

### 継承

クラスは親クラスを指定して継承できます。

```lisp
(defclass employee (person)
  ((id :initarg :id :accessor id)))

(defparameter *e* (make-instance 'employee :name "Bob" :age 25 :id 1))
(name *e*)                       ; => "Bob"
(id *e*)                         ; => 1
```

`employee` は `person` のスロットとメソッドを引き継ぎます。`:class` スロットでメタクラスを指定する場合など、詳細な制御はここでは扱いません。

### 総称関数とメソッド

CLOS のメソッドは、クラス（型）ごとに定義します。`defgeneric` で総称関数を宣言し、`defmethod` で実装を書きます。

```lisp
(defgeneric describe-it (obj))

(defmethod describe-it ((obj person))
  (format nil "~A (~A years old)" (name obj) (age obj)))

(defmethod describe-it ((obj employee))
  (format nil "~A, id ~A" (call-next-method) (id obj)))

(describe-it *p*)                ; => "Alice (30 years old)"
(describe-it *e*)                ; => "Bob (25 years old), id 1"
```

メソッドの引数リストの `(obj person)` は、`obj` が `person` のインスタンスのときだけ適用されることを表します。引数が 1 つの場合は、より具体的なクラスのメソッドが選ばれます。引数が複数のときの適用順は、各引数のクラスの優先順位を組み合わせて決まります。

`:before`、`:after`、`:around` を付けたメソッドでは、主メソッドの前後に処理を挟めます。

```lisp
(defmethod describe-it :before ((obj employee))
  (format t "~%[debug] ~A~%" (name obj)))
```

`:around` メソッドの中では `call-next-method` で次のメソッドを呼べます。`:before` と `:after` の呼び出し順は決まっています。子クラスのインスタンスに、子と親の両方のメソッドがある場合、順序は次のとおりです。

1. 子の `:before`
2. 親の `:before`
3. 子の主メソッド
4. 親の `:after`
5. 子の `:after`

`:before` は具体的なクラスから順に、`:after` は逆の順に呼ばれます。

> **補足** CLOS はメソッドがクラスに属するのではなく、総称関数に属する点が、多くのオブジェクト指向言語と異なります。同じ名前の総称関数に、複数のクラス用のメソッドを定義できます。また、`print-object` を定義すると、`print` や `format` での表示をカスタマイズできます。

## 8.4 まとめ

- ハッシュテーブルは `make-hash-table`、`:test` に比較方法を指定する。
- `gethash` は値と存在の真偽値を返す。
- 構造体は `defstruct` で定義し、コンストラクタ・述語・アクセサが自動で作られる。
- CLOS は `defclass` と `make-instance`、`defgeneric` と `defmethod` でクラスと振る舞いを定義する。

## 8.5 演習

1. `:test #'equal` のハッシュテーブルに文字列のキーで 3 件登録し、`gethash` で取り出せ。
2. `defstruct` で `book`（`title` と `author`）を定義し、インスタンスを作れ。
3. `defclass` で `animal` とその子クラス `dog` を作り、`speak` 総称関数にメソッドを定義せよ。
