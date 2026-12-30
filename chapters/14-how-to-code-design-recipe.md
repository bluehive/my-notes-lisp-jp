---
type: Chapter
title: 小さなコードの設計レシピ

description: データ設計、関数設計、テストと最終レビュー（おまけ）
tags:
  - common-lisp
  - design-recipe
---

# 第14章 小さなコードの設計レシピ（おまけ）

この章はおまけの章です。小さな関数を書くときの設計の手がかりを明示します。考え方は How to Design Programs (HTDP) のデザインレシピを Common Lisp 向けに移植したもので、逐語訳ではありません。第1章から第9章の基礎を前提とします。コード例は `examples/ch14-design-recipe.lisp` にあります。

## 1. デザインレシピの流れ

```plaintext
データ設計
    |
    v
関数テンプレート
    |
    v
具体例・テスト
    |
    v
実装
    |
    v
テスト・レビュー・改善
```

中心となる原則は次の 5 つです。

1. まずデータから始める。
2. データ構造から関数テンプレートを導く。
3. 実装する前に具体例を書く。
4. 仕様に従って実装する。
5. テストし、レビューし、リファクタリングする。

## 2. データ設計

### 2.1 基本データ: `double-number` の例

- データの説明: Number は Common Lisp の実数である。
- 関数の仕様: `double-number: Number -> Number`。与えられた数値の 2 倍を返す。
- 具体例とテスト:

```lisp
(assert (= (double-number 2) 4))
(assert (= (double-number 3.5) 7.0))
(assert (= (double-number 0) 0))
```

- スタブ（仮の実装）:

```lisp
(defun double-number (n)
  0)
```

- 実装:

```lisp
(defun double-number (n)
  (* 2 n))
```

スタブは仕様だけを先に固定するための仮の実装です。テンプレートはデータの構造から関数の骨組みを導いたもので、スタブとは役割が異なります。

なお、SBCL の `COMMON-LISP-USER` パッケージでは `double` は SB-ALIEN のロックされたシンボルに触れるため、そのままでは定義できません。この章と例では `double-number` と名付けます。

### 2.2 列挙: 信号機

有限個の値からなるデータは、シンボルと `case` で表せます。

```lisp
(defparameter *traffic-lights* '(:red :green :yellow))

(defun traffic-light-next (light)
  "次の信号状態を返す。LIGHT は *TRAFFIC-LIGHTS* のいずれかであること。"
  (case light
    (:red :green)
    (:green :yellow)
    (:yellow :red)
    (otherwise
      (error "Invalid traffic light: ~A" light))))
```

列挙の関数は、想定外の値の扱いを仕様に含めることが重要です。ここでは `otherwise` 節でエラーを送出します。

### 2.3 範囲: パーセンテージ

数値データには上下限を明示します。`deftype` による型制約と、述語による実行時検証は別の仕組みです。実行時に値を検証する場合は述語を使います。

```lisp
(deftype percentage ()
  '(real 0 100))

(defun percentage-p (n)
  (and (realp n)
       (<= 0 n 100)))
```

`percentage` 型は `typep` や `check-type` でも使えます。

```lisp
(typep 50 'percentage) ; => T
(typep 101 'percentage) ; => NIL

(defun validate-percentage (n)
  (check-type n percentage)
  n)
```

| 範囲 | Common Lisp の式 |
| --- | --- |
| [0, 100] | `(and (realp n) (<= 0 n 100))` |
| (0, 100) | `(and (realp n) (< 0 n 100))` |

### 2.4 和集合: 存在する ID

Valid-ID は NIL（ID が存在しない）または整数です。

```lisp
(defun valid-id-p (x)
  (or (null x)
      (integerp x)))

(defun has-valid-id-p (x)
  "ID が存在するとき T を返す。"
  (cond
    ((null x) nil)
    ((integerp x) t)
    (t (error "Invalid ID: ~A" x))))
```

### 2.5 複合データ: 人物

名前と年齢を持つ Person は `defstruct` で表します。

```lisp
(defstruct person name age)

(defun birthday (person)
  "年齢を 1 増やした新しい Person を返す。"
  (make-person
   :name (person-name person)
   :age (1+ (person-age person))))
```

## 3. リストと再帰

### 3.1 構造的再帰: リストの合計

数値のリストは、空リストか、数値と次の数値リストを含む cons セルです。このデータ定義からテンプレートが導けます。

```lisp
(defun sum-list (lst)
  "リスト内のすべての数値の合計を返す。"
  (cond
    ((null lst) 0)
    (t (+ (car lst)
          (sum-list (cdr lst))))))
```

構造的再帰には、基底ケース、再帰ケース、基底ケースへの進行、停止性という 4 点を確認します。

### 3.2 高階関数

```lisp
(defun double-all (numbers)
  (mapcar #'double-number numbers))
```

すでに書いた `double-number` を `mapcar` の引数にできます。関数テンプレートを見直すよい機会です。

### 3.3 相互再帰: 偶数と奇数

2 つの関数が互いを呼び合う再帰です。次の例は 0 以上の整数を前提とします。負数では停止しません。`even-number-p` の定義時点で `odd-number-p` は未定義のため、SBCL では未定義関数への警告が出る場合があります。そのため相互参照する関数は `declaim` の `ftype` で宣言しておきます。負数を渡すと停止しないことは、タイムアウト付きで実行するなど外部から確認してください。

```lisp
(declaim (ftype (function (integer) boolean) even-number-p odd-number-p))
(defun even-number-p (n)
  (cond ((zerop n) t)
        (t (odd-number-p (1- n)))))

(defun odd-number-p (n)
  (cond ((zerop n) nil)
        (t (even-number-p (1- n)))))
```

### 3.4 生成再帰

構造的再帰が元のデータ構造に従うのに対し、生成再帰は実行中に新しい部分問題を生成します。最大公約数のユークリッドの互除法が例です。

```lisp
(defun my-gcd (a b)
  "A、B は 0 以上の整数であること。最大公約数を返す。"
  (if (zerop b)
      a
      (my-gcd b (mod a b))))
```

適用場面には分割統治、二分探索、クイックソート、再帰的数値アルゴリズムなどがあります。

## 4. テストと検証

### 4.1 assert による確認

```lisp
(assert (= (+ 1 2) 3))
(assert (equal '(1 2) '(1 2)))
(assert (string= "hello" "hello"))
```

### 4.2 FiveAM（任意の依存）

FiveAM は Common Lisp 用のテストフレームワークです。導入する場合は先に `(ql:quickload :fiveam)` を実行し、その後にパッケージを定義してください（quickload 前に `defpackage` すると `:fiveam` パッケージがなく失敗します）。このリポジトリのテストは FiveAM に依存しません。例は `assert` のみで確認しています。なお次の例はテストパッケージ内で対象関数を定義しています。実際のコードでは、対象関数のパッケージと同じパッケージでテストを書くか、対象パッケージを参照する形に置き換えてください。

```lisp
(defpackage :design-recipe-tests
  (:use :cl :fiveam))

(in-package :design-recipe-tests)

(defun double-number (n) (* 2 n))

(def-suite design-recipe-suite)
(in-suite design-recipe-suite)

(test double-number-test
  (is (= (double-number 2) 4))
  (is (= (double-number 3.5) 7.0)))

(run! 'design-recipe-suite)
```

## 5. 最終レビュー

関数を完成と判断する前に確認します。

| ステップ | 確認事項 |
| --- | --- |
| データ | データの意味は明確か |
| 表現 | 表現は適切か |
| 具体例 | 代表的な具体例があるか |
| 仕様 | 関数の目的は明確か |
| テンプレート | データ構造に沿っているか |
| 実装 | 仕様どおり実装されているか |
| テスト | 通常値と境界値をテストしたか |
| 改善 | 読みやすく保守しやすいか |

## 6. まとめと演習

- まずデータから始め、データ構造から関数テンプレートを導きます。
- 実装する前に具体例とテストを書き、境界値と不正な入力を仕様に含めます。
- 構造的再帰、相互再帰、生成再帰は、データの構造と部分問題の作り方で区別します。

演習:

1. 数値リストの長さを返す関数を、テンプレートから導いて書いてください。
2. `traffic-light-next` に `:blue` を渡した場合の振る舞いを、仕様とテストの両方に明記してください。
3. `my-gcd` の事前条件（0 以上の整数）を外した場合の挙動を調べ、結果を書いてください。期待結果の例は次のとおりです。

   | 入力 | 結果 |
   | --- | --- |
   | `(my-gcd 0 5)` | 5 |
   | `(my-gcd 12 -18)` | -6 |
   | `(my-gcd -12 18)` | 6 |
   | `(my-gcd 0 0)` | 0 |

## 参考資料

- How to Design Programs: https://htdp.org/
- Practical Common Lisp: https://gigamonkeys.com/book/
- Common Lisp HyperSpec: https://www.lispworks.com/documentation/HyperSpec/Front/index.htm
- FiveAM: https://github.com/lispci/fiveam
- Common Lisp Cookbook: https://lispcookbook.github.io/cl-cookbook/

出典の詳細は `SOURCES.md` を参照してください。
