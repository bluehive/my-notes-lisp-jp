---
type: Chapter
title: ライブプログラミング
description: 実行中の Lisp の状態を保ったまま、関数やデータを変更して確かめる
tags:
  - common-lisp
  - repl
  - slime
  - live-programming
---

# 第12章 ライブプログラミング

REPL 駆動開発の考え方を進めると、アプリケーションを動かしたまま、その中身を変更して確かめるスタイルになります。この章では、それをライブプログラミングと呼び、実例と注意点を扱います。

## 12.1 ライブプログラミングとは

ライブプログラミングは、プログラムを実行しながら、コードやデータを変更し、その結果を対話的に確認していく開発スタイルです。

考え方の要点は次のとおりです。

- プログラムを小さな部品に分ける。部品は 1 つの関数が 1 つの仕事をする形にする。
- 一部分だけを評価する。ファイル全体ではなく、変更したフォームだけを送る。
- 実行中の環境に新しい定義を反映する。すでに起動している Lisp の関数を置き換える。
- 関数を再定義して動作を変更する。呼び出し側のコードを変えずに振る舞いを変える。
- データを調べながら処理を設計する。REPL で実際の値を表示し、形を確かめてから関数を書く。
- REPL を実験環境として使う。一度試した式から、必要な処理を切り出す。

> **補足** 実行中の環境で変更を試せる点は、本番稼働中の無停止更新（ホットリロード）の議論とも関係しますが、この章の中心は、REPL での対話的な確認を通じた開発手法です。変更が常に安全に適用できるとは限らないので、この章の後半で、データ構造や関数のインターフェースを変えた場合の落とし穴を扱います。

## 12.2 実践例1: 関数のライブ更新

同じ REPL セッションの中で、関数を再定義してみます。[examples/live-function-update.lisp](../examples/live-function-update.lisp) にまとめた例です。

最初の定義:

```lisp
(defun greeting ()
  "Hello")
```

REPL で `(greeting)` を呼ぶと `"Hello"` が返ります。次に、同じ名前で関数を定義し直し、`C-c C-c` で送ります。

```lisp
(defun greeting ()
  "Hello, Common Lisp!")
```

もう一度 `(greeting)` を呼ぶと、結果が変わります。呼び出し元の関数 `greet-person` は書き換えていませんが、実行結果は新しい `greeting` を反映します。

```text
v1: "Hello"
call: "Hello, Lisp"
v2: "Hello, Common Lisp!"
call: "Hello, Common Lisp!, Lisp"
```

`greet-person` は定義時に `greeting` の本体を取り込むのではなく、呼ばれるたびに名前から関数を探します。そのため、関数の定義を差し替えるだけで呼び出し側も新しい振る舞いになります。ただし、これは普通の関数呼び出しの場合です。マクロは呼び出し側のコンパイル時に展開されるので、マクロを再定義しても、すでにコンパイル済みの呼び出し側は古い展開のままです。また、`#'greeting` のように関数オブジェクトを値として保持しているコードも、古い関数のままです。

## 12.3 実践例2: ライブカウンター

グローバル変数に状態を持たせ、関数から操作します。[examples/live-counter.lisp](../examples/live-counter.lisp) の例です。

```lisp
(defvar *counter* 0)

(defun reset-counter ()
  (setf *counter* 0))

(defun add-counter (n)
  (incf *counter* n))

(defun counter-value ()
  *counter*)
```

REPL で `(add-counter 3)` を呼ぶと、`*counter*` は 3 になります。値をここで確認します。

```text
initial: 0
after add 3: 3
```

次に `add-counter` を再定義し、1 回の呼び出しで 2 倍の値を足すように変更します。

```lisp
(defun add-counter (n)
  (incf *counter* (* 2 n)))
```

`(add-counter 4)` を呼ぶと、8 が足されて 11 になります。`*counter*` は REPL セッションに残っているので、前の 3 がそのまま使われます。

```text
after redefined add 4: 11
after reset: 0
```

さらに `defvar` と `defparameter` の違いを確かめます。

```text
after defvar 100: 0
after defparameter 100: 100
```

`defvar` はすでに束縛があるので値を変えません。`defparameter` は毎回代入するので値が 100 になります。この違いは、ライブプログラミングで「値を保ちたいか、上書きしたいか」の判断に直結します。

注記: この節の出力は、新しい Lisp プロセスで `examples/live-counter.lisp` を読み込んだ場合の結果です。同じ REPL セッションで `C-c C-k` を使って再読み込みすると、`defvar` が既存の値を保つため、`*counter*` は前の値から始まり、出力は変わります。

## 12.4 実践例3: データの対話的な探索

REPL では、データそのものを表示して確かめられます。[examples/live-data-exploration.lisp](../examples/live-data-exploration.lisp) の例です。

```lisp
(defvar *books*
  (list (list :title "Lisp入門" :price 2000)
        (list :title "SICP" :price 3500)
        (list :title "On Lisp" :price 2800)))
```

REPL で `*books*` と入力すると、リストの構造がそのまま表示されます。`:title` を取り出す式を試し、合計を求める関数を作ります。

```text
titles: ("Lisp入門" "SICP" "On Lisp")
total: 8300
```

値の変更も REPL から行えます。

```lisp
(setf (getf (first *books*) :price) 2200)
```

```text
total after update: 8500
```

要素を追加して、件数と合計を確認します。

```text
count: 4
total after push: 10000
```

ハッシュテーブルも同じように調べられます。

```lisp
(defvar *inventory* (make-hash-table :test #'equal))
```

```lisp
(setf (gethash "Lisp入門" *inventory*) 2)
(setf (gethash "SICP" *inventory*) 1)
(format t "inventory SICP: ~S~%" (gethash "SICP" *inventory*))
(incf (gethash "SICP" *inventory*))
(format t "inventory SICP after incf: ~S~%" (gethash "SICP" *inventory*))
(format t "inventory missing: ~S~%" (gethash "存在しない本" *inventory*))
```

`gethash` は値を返し、第 2 返り値でキーが存在したかを返します。`incf` が `gethash` の場所に書けるので、値の加算も 1 行で済みます。

```text
inventory SICP: 1
inventory SICP after incf: 2
inventory missing: NIL
```

`gethash` で存在しないキーを引くと `NIL` が返ります。キーが本当にないのか、値が `NIL` なのかを区別したいときは第 2 返り値を確認します。

## 12.5 実践例4: 段階的に組み立てる

小さな関数を作り、組み合わせて育てる例です。[examples/slime-demo.lisp](../examples/slime-demo.lisp) の `join-with` を題材にします。

1. まず、区切りを付けずにリストを文字列に連結する処理を REPL で試します。

   ```lisp
   (reduce (lambda (a b) (concatenate 'string a b)) '("a" "b" "c"))
   ```

   結果は `"abc"` です。

2. 区切りを挟むために、2 つの文字列をつなぐ lambda に区切りを入れてみます。

   ```lisp
   (reduce (lambda (a b) (concatenate 'string a ", " b)) '("a" "b" "c"))
   ```

   結果は `"a, b, c"` です。

3. 区切りを引数にした関数として切り出します。空リストのときは空文字列を返します。

   ```lisp
   (defun join-with (sep words)
     (if (null words)
         ""
         (reduce (lambda (a b) (concatenate 'string a sep b)) words)))
   ```

4. REPL で `(join-with ", " '())` と `(join-with "-" '("x" "y"))` を呼び、端のケースを確かめます。

このように、REPL で試した式をそのまま関数の本体に移すと、確かめた通りの動きをする関数になります。ファイルに書いてから一括実行するのではなく、実験・観察・修正を繰り返して組み立てるのが、ライブプログラミングの進め方です。

## 12.6 注意点

ライブプログラミングは強力ですが、実行中の状態とソースファイルの内容が食い違いやすい点に注意が必要です。

### 保存しただけでは反映されない

ソースファイルを保存しても、実行中の Lisp には変更は届きません。`C-c C-c`、`C-c C-k`、`C-c C-l`、`C-M-x` のいずれかで送る必要があります。これは誤操作ではなく仕様です。送るタイミングを自分で選べるので、壊れた定義を途中で送らずに済みます。

### 関数の再定義と既存の呼び出しへの影響

同名の関数を再定義すると、その関数を呼んでいる既存のコードも新しい定義を使います。呼び出し側のコードは変わっていなくても、動作は変わります。引数の数や返す値の形を変えた場合、呼び出し側が壊れていないか確認します。

ただし、マクロは呼び出し側のコンパイル時に展開されるため、マクロを再定義しても既存の呼び出し側は古い展開のままです。`#'greeting` のように関数オブジェクトを値として保持しているコードも、古い関数のままです。インライン展開された呼び出しの扱いは未確認です。

### グローバル変数の状態は残る

ここでいうグローバル変数は、`defvar` や `defparameter` で宣言した特殊変数（special variable）を指します。REPL セッションを閉じるまで、その値は残ります。ファイルのロードだけでは初期値に戻らないことがあります。値に依存した確認をするときは、初期化の関数を用意するか、REPL を再起動します。

### DEFVAR、DEFPARAMETER、DEFCONSTANT の違い

| フォーム | 既存の束縛があるとき | 主な用途 |
| --- | --- | --- |
| `defvar` | 値を変えない | 状態を保つ変数。ライブ更新で値を残したいとき |
| `defparameter` | 値を上書きする | 設定値。ロードし直すたびに初期値に戻したいとき |
| `defconstant` | 値を変更できない | 変わらない定数。再定義は未定義の動作とされる |

`defvar` の値が古いまま見えるときは、`C-M-x` を使うと変数を未束縛にしてから評価し直せます（第10章）。ただし、実行中のほかの関数がその変数の値を前提にしている場合、その前提も崩れるので注意します。

### パッケージの状態

REPL のカレントパッケージと、ソースバッファのパッケージが一致しないことがあります。シンボルが別のパッケージに入ってしまうと、正しく定義したつもりでも未定義エラーになります。

- ソースバッファで `C-c ~`（`slime-sync-package-and-default-directory`）を実行すると、REPL のパッケージとディレクトリがバッファの値に合わせられる。
- REPL でパッケージを切り替えるときは `C-c M-p`（`slime-repl-set-package`）。
- `defpackage` の変更（`:use` や `:export` の追加など）は、反映されないことがある。再評価で足りる変更とそうでない変更の区別は未確認。確実を期すなら、REPL を再起動してファイルを読み込み直す。

### ファイルの変更と実行中の定義の違い

ソースファイルの内容と、実行中の Lisp の定義は別物です。ファイルを編集して保存しただけでは、実行中の定義は古いまま残ります。逆に、REPL で再定義したがファイルには書いていない、という状態にもなります。作業を区切ったら、ファイルと REPL の定義が一致しているか確認します。

### ASDF によるシステムのロードと再ロード

ライブラリやアプリケーションを ASDF のシステムとして定義している場合、ロードは次のように行います。

```lisp
(asdf:load-system "my-system")
```

ASDF は、システム定義に含まれるファイルについて、ソースと生成済みファイルのタイムスタンプを比較し、変更されたファイルだけをコンパイルしてロードします。そのため、対象のファイルを保存したあとに `asdf:load-system` を呼べば、変更が反映されます。対象はシステム定義に含まれるファイルだけで、未保存のバッファや `.asd` 自体の変更は含まれません。`.asd` を変更した場合は、システム定義の読み直しが必要です。また、REPL で直接再定義した内容は ASDF の管理外なので、システムの再ロードでは追跡できません。

### マクロ変更時の再コンパイル

マクロはコンパイル時に展開されます。マクロの定義を変更しても、そのマクロを使っている関数は古い展開のままです。マクロを変更したら、それを使う関数も再コンパイルする必要があります。ASDF を使っている場合は、依存関係が正しく宣言されていれば、ASDF が利用側も再コンパイルするとされていますが、伝播の条件の詳細は未確認です。

### 状態が複雑になったら REPL を再起動する

シンボルの再定義、不要なパッケージ、古い値が残ったグローバル変数など、状態が分からなくなったら、REPL を再起動してファイルから読み込み直します。`M-x slime-restart-inferior-lisp` は、`M-x slime` で起動した処理系（inferior プロセス）を起動し直して接続をやり直します。`M-x slime-connect` で外部の処理系に接続している場合は使えないので、その処理系を終了して起動し直すか、Emacs から切断してから確認します。確実に初期状態から確認したいときは、この方法が速いです。

### 安全でないライブ更新

データ構造の形を変えたり、関数の引数や返り値の仕様を変えたりすると、実行中の状態と新しい定義の間で不整合が起きます。たとえば、あるクラスのスロット名を変えたのに、すでに作ってあるインスタンスが古い形のまま残っている、といった状態です。ライブ更新は、変更の影響範囲を把握できるときに使います。インターフェースを変えるときは、REPL を再起動して確認する方が安全な場合があります。

## 12.7 まとめと演習

- ライブプログラミングは、実行中の Lisp の状態を保ったまま、関数やデータを変更して確かめる開発スタイルである。
- 再定義した関数は、通常の関数呼び出しでは呼び出し側のコードを変えなくても新しい定義が使われる。ただし、マクロ展開済みの呼び出しや、関数オブジェクトを保持したコードは影響を受けない。
- 状態は REPL セッションに残る。`defvar` は値を持ち越し、`defparameter` は上書きする。
- 保存しただけでは反映されない。送る操作を明示的に行う。
- インターフェースの変更や状態の混乱は、不整合の原因になる。必要なら REPL を再起動する。

演習:

1. `greeting` を再定義し、呼び出し側の関数の結果がどう変わるか REPL で確認せよ。
2. `*counter*` を増やす関数を 2 種類作り、`defvar` と `defparameter` で再読み込みしたときの値の違いを確かめよ。
3. マクロを 1 つ定義し、それを使う関数を書いたあと、マクロを変更して、利用側を再コンパイルしないと結果が変わらないことを確かめよ。

## 12.8 参考

- 操作一覧: [cheatsheets/slime-cheatsheet.md](../cheatsheets/slime-cheatsheet.md)
- 手順の書式: [cheatsheets/repl-workflow.md](../cheatsheets/repl-workflow.md)
- 実例のコード: [examples/live-function-update.lisp](../examples/live-function-update.lisp)、[examples/live-counter.lisp](../examples/live-counter.lisp)、[examples/live-data-exploration.lisp](../examples/live-data-exploration.lisp)
