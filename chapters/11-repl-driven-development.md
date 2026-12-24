---
type: Chapter
title: REPL 駆動開発
description: REPL を中心に、書く・評価する・確かめるを繰り返す開発の進め方
tags:
  - common-lisp
  - repl
  - slime
  - development
---

# 第11章 REPL 駆動開発

前章では SLIME の操作を扱いました。この章では、その操作を使って「REPL を中心にした開発」（REPL driven development）の進め方を説明します。

手順の書式は [cheatsheets/repl-workflow.md](../cheatsheets/repl-workflow.md) にまとめています。

## 11.1 従来型の開発との違い

多くの言語では、ファイルにコードを書いて保存し、実行して結果を見る、という流れで開発します。これを「ファイルを最初から最後まで書いて実行する従来型」と呼ぶことにします。

Common Lisp の REPL 駆動開発では、関数を 1 つ書くたびに実行中の Lisp に送り、その場で呼んで結果を見ます。違いを表にすると次のようになります。

| 項目 | 従来型 | REPL 駆動開発 |
| --- | --- | --- |
| 実行の単位 | プログラム全体 | 関数 1 個、式 1 個 |
| 結果を見るまでの時間 | ファイルを保存して実行し直すまで | 送った直後 |
| 誤りの発見 | 実行してエラーや出力を見る | その場で戻り値や引数を確認する |
| 状態の持ち方 | 実行のたびに初期状態から | 実行中の Lisp に残っていく |
| 向く作業 | 手順が固まった処理の再実行 | 小さな部品を試しながら組み立てる |

従来型が悪いわけではありません。REPL 駆動開発は、関数の動きを確かめながら組み立てるのに向いています。完成したコードを最初から順に動かす確認は、あとでテストとして行います。

## 11.2 開発サイクル

基本のサイクルは次の 7 段階です。

1. 小さな関数を定義する。
2. REPL で評価する。
3. 結果を確認する。
4. 関数を修正する。
5. 再評価する。
6. 他の関数との連携を確認する。
7. 必要に応じてテストを実行する。

重要なのは、1 回の試行を小さく保つことです。関数を 1 つ書いたら、その関数だけを Lisp に送り、引数を変えて何度か呼びます。戻り値が予想と違えば、その場で直します。

## 11.3 評価コマンドの違い

第10章で出てきた評価のコマンドの違いを整理します。

| キー | コマンド | 対象 | 何をするか | コンパイル |
| --- | --- | --- | --- | --- |
| `C-c C-c` | `slime-compile-defun` | 現在のトップレベルフォーム | コンパイルして定義を置き換える | する |
| `C-M-x` | `slime-eval-defun` | 現在のトップレベルフォーム | フォームを評価する | しない |
| `C-c C-k` | `slime-compile-and-load-file` | バッファ全体 | ファイル全体をコンパイルしてロードする | する |
| `C-c C-l` | `slime-load-file` | 指定したファイル | ファイルをロードする | 指定による |

使い分けの目安は次のとおりです。

- **`C-c C-c`**: いちばんよく使う。関数を直したらこれで送る。コンパイル時の警告も確認できる。
- **`C-M-x`**: 式をそのまま評価したいとき。`defparameter` で設定を変更したときや、`defvar` の値を上書きしたいとき。
- **`C-c C-k`**: ファイルを書き終えたとき、定義の順序ごと Lisp に読ませたいとき。
- **`C-c C-l`**: 別のファイルを読み込みたいとき。

どれも、**ファイルを保存する操作とは別**です。保存しただけでは実行中の Lisp には届きません（第12章で詳しく扱います）。

## 11.4 実践例

この節のコードは [examples/slime-demo.lisp](../examples/slime-demo.lisp) にまとめてあります。実際の SLIME では、部分ごとに `C-c C-c` を押して確認します。ここでは、ファイル全体を SBCL で実行した結果を示します。

### 数値計算

```lisp
(defun square (x)
  (* x x))

(defun average (a b)
  (/ (+ a b) 2))
```

`average` の結果が整数にならないときは、有理数で返ります。REPL で確かめると、`(average 3 4)` は `7/2` です。

```text
square: 49
average: 7/2
```

### リスト操作

```lisp
(defun sum-list (xs)
  (reduce #'+ xs :initial-value 0))

(defun keep-even (xs)
  (remove-if-not #'evenp xs))
```

`(sum-list '(1 2 3 4))` は `10`、`(keep-even '(1 2 3 4 5 6))` は `(2 4 6)` です。

```text
sum-list: 10
keep-even: (2 4 6)
```

### 文字列処理

```lisp
(defun join-with (sep words)
  (if (null words)
      ""
      (reduce (lambda (a b) (concatenate 'string a sep b)) words)))

(defun shout (s)
  (concatenate 'string (string-upcase s) "!"))
```

```text
join-with: "a, b, c"
shout: "HELLO!"
```

REPL で `(join-with ", " '("a" "b" "c"))` を評価し、区切りを `"-"` に変えて試す、といった確認を繰り返します。

### データ構造の変更

```lisp
(defun make-user (name age)
  (list :name name :age age))

(defun birthday (user)
  (incf (getf user :age)))
```

`birthday` は渡されたプロパティリストの `:age` をその場で 1 増やします。戻り値は増やしたあとの値です。

```text
user: (:NAME "Alice" :AGE 31)
```

`incf` が `getf` の場所を書き換えるため、元のリストの内容が変わります。

### 関数の再定義

同じ名前で `defun` をもう一度評価すると、関数が置き換わります。

```lisp
(defun greeting ()
  "Hello")

;; 再定義
(defun greeting ()
  "Hello, Common Lisp!")
```

```text
greeting v1: "Hello"
greeting v2: "Hello, Common Lisp!"
```

呼び出し側は関数名で解決されるので、再定義のあとは新しい定義が使われます。この仕組みと注意点は第12章で扱います。

## 11.5 テストを実行する

REPL で試したあと、リポジトリのテストを流して、既存のサンプルが壊れていないか確認します。

```bash
bash tests/run-tests.sh
```

`examples/` のファイルは、REPL で 1 つずつ評価する代わりにまとめて実行できる形にしてあります。REPL での確認とテストは役割が違います。

- REPL: 関数を試す、結果を確かめる、修正する。
- テスト: 決まった入力に対して期待どおりの出力が出るか、再現可能に確認する。

## 11.6 まとめと演習

- REPL 駆動開発は、小さな関数を書いては送り、呼んで確かめる開発の進め方である。
- `C-c C-c` は 1 フォームのコンパイル、`C-M-x` は評価、`C-c C-k` はバッファ全体のコンパイルとロード、`C-c C-l` はファイルのロード。
- ファイルの保存と、Lisp への反映は別の操作である。

演習:

1. `average` を書き、`(average 3 4)` が `7/2` になることを REPL で確認せよ。
2. `keep-even` を書き換えて、奇数のリストを返す `keep-odd` を作り、`C-c C-c` で送って試せ。
3. `C-c C-k` で `slime-demo.lisp` を読み込み、`C-c C-d d` で `join-with` のドキュメント文字列を確認せよ。
