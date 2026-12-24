---
type: Cheatsheet
title: SLIME チートシート
description: SLIME の操作を目的別にまとめた一覧
tags:
  - common-lisp
  - slime
  - emacs
  - cheatsheet
---

# SLIME チートシート

キーは SLIME 2.32 の `slime.el` と `contrib/slime-repl.el` のキーマップを確認して記載しています。バージョンや設定によって割り当てが変わる場合があります（第10章の注記を参照）。

「種別」欄の意味:

- **SLIME**: SLIME 独自のコマンド。
- **Emacs 標準を置換**: Emacs 標準のキーの位置を、SLIME が独自のコマンドに置き換えたもの。

## 起動・接続

| 操作 | キー | コマンド | 種別 |
| --- | --- | --- | --- |
| SLIME を起動する | `M-x slime` | `slime` | SLIME |
| REPL へ移動する（ソースバッファから） | `C-c C-z` | `slime-switch-to-output-buffer` | SLIME |
| 接続の一覧を見る | `C-c C-x c` | `slime-list-connections` | SLIME |
| 次の接続に切り替える | `C-c C-x n` | `slime-next-connection` | SLIME |
| 実行中の Lisp を中断する | `C-c C-b` | `slime-interrupt` | SLIME |
| Lisp 処理系を終了する | `M-x slime-quit-lisp` | `slime-quit-lisp` | SLIME |
| パッケージとディレクトリを同期する | `C-c ~` | `slime-sync-package-and-default-directory` | SLIME |

注記: REPL バッファでは `C-c C-z` は `slime-nop`（何もしない）に割り当てられています。REPL から REPL への移動は意味がないためです。

## コード評価

| 操作 | キー | コマンド | 種別 |
| --- | --- | --- | --- |
| 直前の式を評価する | `C-x C-e` | `slime-eval-last-expression` | Emacs 標準を置換 |
| 式をミニバッファから入力して評価する | `C-c C-e` | `slime-interactive-eval` | SLIME |
| 現在のトップレベルフォームをコンパイルする | `C-c C-c` | `slime-compile-defun` | SLIME |
| 現在のトップレベルフォームを評価する | `C-M-x` | `slime-eval-defun` | SLIME |
| バッファのファイルをコンパイルしてロードする（未保存なら保存を促す） | `C-c C-k` | `slime-compile-and-load-file` | SLIME |
| ファイルをロードする | `C-c C-l` | `slime-load-file` | SLIME |
| リージョンを評価する | `C-c C-r` | `slime-eval-region` | SLIME |
| 直前の式を pretty-print して評価する | `C-c C-p` | `slime-pprint-eval-last-expression` | SLIME |
| マクロを 1 段展開する | `C-c C-m` | `slime-expand-1` | SLIME |
| マクロを最後まで展開する | `C-c M-m` | `slime-macroexpand-all` | SLIME |

注記:

- `C-c C-e` はバージョンによって意味が異なります。SLIME 2.32 ではミニバッファから式を入力して評価する `slime-interactive-eval` です。古い版では「直前の式の評価」でした。直前の式の評価は `C-x C-e` を使います。
- `C-M-x` は `defvar` で始まるフォームだけ、変数を一度未束縛にしてから評価し直します（`slime-re-evaluate-defvar`）。
- REPL バッファの `C-c C-c` は、コンパイルではなく実行の中断（`slime-interrupt`）です。

## コードナビゲーション

| 操作 | キー | コマンド | 種別 |
| --- | --- | --- | --- |
| シンボルの定義へ移動する | `M-.` | `slime-edit-definition` | Emacs 標準を置換 |
| 定義の移動元へ戻る | `M-,` | `slime-pop-find-definition-stack` | SLIME |
| 呼び出し元の一覧 | `C-c <` | `slime-list-callers` | SLIME |
| 呼び出し先の一覧 | `C-c >` | `slime-list-callees` | SLIME |
| シンボルの使用箇所を探す | `M-?` | `slime-edit-uses` | SLIME |
| シンボルを検索する（apropos） | `C-c C-d a` | `slime-apropos` | SLIME |
| シンボルの説明を見る | `C-c C-d d` | `slime-describe-symbol` | SLIME |
| 関数の説明を見る | `C-c C-d f` | `slime-describe-function` | SLIME |
| ドキュメントを引く | `C-c C-d h` | `slime-documentation-lookup` | SLIME |
| スペースを挿入し、引数の一覧を表示する | `SPC` | `slime-space` | SLIME |

注記: `C-c C-d h` は既定で HyperSpec の参照（`hyperspec-lookup`）を呼びます。ブラウザを開くため、オフラインでは使えません。

## デバッグ

| 操作 | キー | コマンド | 種別 |
| --- | --- | --- | --- |
| エラー時のデバッガ（SLDB） | 自動で開く | `sldb` | SLIME |
| Restart を番号で選ぶ | `0`〜`9` | `sldb-invoke-restart` | SLIME |
| 名前で Restart を選ぶ | `I` | `sldb-invoke-restart-by-name` | SLIME |
| 続行する | `c` | `sldb-continue` | SLIME |
| フレームから戻る | `R` | `sldb-return-from-frame` | SLIME |
| フレームを再実行する | `r` | `sldb-restart-frame` | SLIME |
| バックトレースを上下に移動する | `n` / `p` | `sldb-down` / `sldb-up` | SLIME |
| フレームの詳細を開閉する | `t` | `sldb-toggle-details` | SLIME |
| フレームのソースを表示する | `v` | `sldb-show-source` | SLIME |
| フレーム内で式を評価する | `e` | `sldb-eval-in-frame` | SLIME |
| フレーム内で値を検査する | `i` | `sldb-inspect-in-frame` | SLIME |
| フレーム内で pretty-print 評価する | `d` | `sldb-pprint-eval-in-frame` | SLIME |
| オブジェクトを検査する | `C-c I` | `slime-inspect` | SLIME |
| 関数のトレースを切り替える | `C-c C-t` | `slime-toggle-trace-fdefinition` | SLIME |
| シンボルを検索する（apropos） | `C-c C-d a` | `slime-apropos` | SLIME |

インスペクタ（検査画面）内の主なキー: `RET`（対象を開く）、`l`（戻る）、`n`（次へ）、`d`（説明）、`p`（pretty-print）、`e`（評価）、`g`（再検査）、`h`（履歴）。

## REPL 操作

| 操作 | キー | コマンド | 種別 |
| --- | --- | --- | --- |
| 前の入力履歴 | `M-p` | `slime-repl-previous-input` | SLIME |
| 次の入力履歴 | `M-n` | `slime-repl-next-input` | SLIME |
| 履歴を前方検索 | `M-r` | `slime-repl-previous-matching-input` | SLIME |
| 履歴を後方検索 | `M-s` | `slime-repl-next-matching-input` | SLIME |
| 前のプロンプトへ | `C-c C-p` | `slime-repl-previous-prompt` | SLIME |
| 次のプロンプトへ | `C-c C-n` | `slime-repl-next-prompt` | SLIME |
| 入力中の文字を消す | `C-c C-u` | `slime-repl-kill-input` | SLIME |
| 直前の出力を消す | `C-c C-o` | `slime-repl-clear-output` | SLIME |
| REPL バッファを消す | `C-c M-o` | `slime-repl-clear-buffer` | SLIME |
| パッケージを切り替える | `C-c M-p` | `slime-repl-set-package` | SLIME |
| ショートカットを呼ぶ | `,` | `slime-handle-repl-shortcut` | SLIME |

注記:

- 評価結果は Common Lisp の標準どおり `*`（直近）、`**`、`***` で参照できます。
- 複数値は `/`（直近）、`//`、`///` に保存されます。
- `,` の割り当ては `slime-repl.el` の REPL 用キーマップにあります。`slime-fancy` には `slime-repl` が含まれます。`,` のあとに `help` と入力するとショートカットの一覧を表示しますが、`slime-repl` 単体で同じ動作になるかは未確認です。
