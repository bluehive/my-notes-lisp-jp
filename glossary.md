---
type: Glossary
title: 用語集
description: Common Lisp の基本用語の日英対訳と短い説明
tags:
  - common-lisp
  - glossary
---

# 用語集

| 日本語 | 英語 | 説明 |
| --- | --- | --- |
| S 式 | S-expression | リストとアトムでできた式。コードとデータの共通の表記。 |
| フォーム | form | 評価の対象になる式。 |
| アトム | atom | リストではない値。数値・文字・シンボルなど。 |
| コンスセル | cons cell | `car` と `cdr` の 2 つの要素を持つ最小の組。 |
| リスト | list | コンスセルを鎖状につないだもの。終端の `cdr` が `NIL` のものを真のリスト（proper list）と呼ぶ。 |
| シンボル | symbol | 名前を持つオブジェクト。変数名や関数名に使う。 |
| キーワード | keyword | `:` で始まるシンボル。キーワード引数に使うほか、プロパティリストのキーにも使う。 |
| 特殊形式 | special form | 特殊オペレータを使った式。引数の評価規則が通常の関数呼び出しと異なる。例: `if`、`defun`。 |
| 特殊オペレータ | special operator | 引数の評価規則が通常の関数呼び出しと異なる演算子。`if`、`let`、`defun` など。 |
| マクロ | macro | 評価の前に式を別の式へ展開するもの。 |
| 関数 | function | 引数を受け取り値を返すオブジェクト。 |
| パッケージ | package | シンボルの名前空間。 |
| クロージャ | closure | 定義時の環境を抱えた関数。 |
| 特殊変数 | special variable (dynamic variable) | `defvar` や `defparameter` などで宣言した変数。束縛は動的スコープで働く。`*名前*` と書くのは慣習。 |
| グローバル変数 | global variable | 非公式な呼び名。`defvar` などで定義した特殊変数を指すことが多い。本ノートでは「特殊変数」を主な用語とする。 |
| ローカル変数 | local variable | `let` などで作る、スコープを限定した変数。 |
| ドキュメント文字列 | documentation string | 関数などの定義に付ける説明用の文字列。`documentation` で取り出せる。 |
| 場所 | place | `setf` で書き込める位置を指す式。変数、配列要素、プロパティリストの値など。 |
| プロパティリスト | property list (plist) | キーと値を交互に並べたリスト。`getf` で値を調べる。 |
| 有理数 | ratio | 分子と分母で表す正確な数。`(/ 1 3)` の結果。 |
| 指令 | directive | `format` の書式文字列で `~` から始まる表示の指定。`~A`、`~S`、`~%` など。 |
| ベクタ | vector | 添字で要素にアクセスする配列。文字列は文字のベクタ。 |
| 高階関数 | higher-order function | 関数を引数として受け取る、または関数を返す関数。 |
| 複数値 | multiple values | 1 つの式から複数の値を返す仕組み。`floor` などが使う。 |
| REPL | Read-Eval-Print Loop | 読む・評価する・表示するを繰り返す対話環境。 |
| SLIME | Superior Lisp Interaction Mode for Emacs | Emacs から Common Lisp を対話的に開発するためのモード。 |
| SWANK | Swank | Lisp 処理系の中で動く、SLIME のサーバ側。 |
| SLDB | SLIME Debugger | SLIME のデバッガ。エラー時に開き、Restart とバックトレースを表示する。 |
| インスペクタ | inspector | オブジェクトの内部構造を表示・移動する画面。`C-c I` で開く。 |
| トレース | trace | 関数の呼び出しと戻り値を表示する機能。`C-c C-t` で切り替える。 |
| apropos | apropos | 名前の一部からシンボルを検索する機能。`C-c C-d a`。 |
| 再定義 | redefinition | 同じ名前で関数や変数を定義し直すこと。 |
| ライブプログラミング | live programming | 実行中のプログラムを変更しながら確かめる開発スタイル。 |
| ASDF | Another System Definition Facility | Common Lisp のシステム定義とロードの仕組み。 |
| ショートカット | REPL shortcut | REPL で `,` から呼ぶコマンド。`slime-fancy` に含まれる。 |
| 束縛 | binding | 名前と値の対応。`let` や関数の引数で作られる。 |
| レキシカルスコープ | lexical scope | コードの見た目で有効範囲が決まるスコープ。 |
| ダイナミックスコープ | dynamic scope | 呼び出し時の束縛に従うスコープ。特殊変数で使われる。 |
| ドット対 | dotted pair | `(a . b)` の形のコンスセル。 |
| 連想リスト | association list (alist) | キーと値の組を並べたリスト。`assoc` で引く。 |
| ハッシュテーブル | hash table | キーから値をすばやく引く表。`gethash` で引く。 |
| 構造体 | structure | `defstruct` で定義する、名前付きスロットを持つ型。 |
| CLOS | Common Lisp Object System | Common Lisp のオブジェクトシステム。 |
| クラス | class | `defclass` で定義する型。`make-instance` でインスタンスを作る。 |
| 総称関数 | generic function | 複数のメソッドをまとめる関数。`defgeneric` で定義する。 |
| メソッド | method | 総称関数に、クラスごとに定義する実装。`defmethod` で書く。 |
| ストリーム | stream | 文字やデータの入出力の窓口。ファイルや標準出力。 |
