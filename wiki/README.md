---
type: Guide
title: Wiki掲載用プレテキスト
description: SQ3R構成でWikiに載せるための生成テキストと、その生成・掲載手順
tags:
  - common-lisp
  - wiki
  - sq3r
---

# Wiki掲載用プレテキスト

GitHub Wiki に載せる前の原稿です。SQ3R (Survey-Question-Read-Recite-Review) 構成になっています。

- Survey: `Home.md` の全体地図・逆引き表・読み方
- Question: 各章ページ冒頭の問い3つ
- Read: `chapters/` の本文そのもの
- Recite: 各節末尾の暗唱1行
- Review: 章末の確認（答えは折り畳み）と `巻末総復習.md`

## 正本と生成

正本は `chapters/*.md` と `glossary.md` です。`wiki/*.md` は生成物なので、直接編集しないでください。

- 本文を直すとき: `chapters/` 側を直す
- 問い・暗唱・確認を直すとき: `tools/build-wiki-pretext.py` のデータを直す
- 再生成: リポジトリのルートで `python3 tools/build-wiki-pretext.py`

生成スクリプトは、Recite の節見出しが本文に見つからないとエラーで止まります。
章の見出しを変えたら、スクリプト側の見出しも合わせて直してください。

## ページ対応表

| ファイル | Wikiページ名 | 生成元 |
| --- | --- | --- |
| `Home.md` | Home | スクリプト内のテンプレート |
| `01-基本.md` | 01-基本 | `chapters/01-basics.md` |
| `02-論理と等価性.md` | 02-論理と等価性 | `chapters/02-logic-and-equality.md` |
| `03-反復処理.md` | 03-反復処理 | `chapters/03-looping.md` |
| `04-ローカル変数と関数.md` | 04-ローカル変数と関数 | `chapters/04-local-variables-and-functions.md` |
| `05-関数の応用.md` | 05-関数の応用 | `chapters/05-functions.md` |
| `06-リスト.md` | 06-リスト | `chapters/06-lists.md` |
| `07-シーケンス.md` | 07-シーケンス | `chapters/07-sequences.md` |
| `08-データ構造.md` | 08-データ構造 | `chapters/08-data-structures.md` |
| `09-その他.md` | 09-その他 | `chapters/09-other.md` |
| `10-EmacsとSLIME.md` | 10-EmacsとSLIME | `chapters/10-emacs-and-slime.md` |
| `11-REPL駆動開発.md` | 11-REPL駆動開発 | `chapters/11-repl-driven-development.md` |
| `12-ライブプログラミング.md` | 12-ライブプログラミング | `chapters/12-live-programming.md` |
| `巻末総復習.md` | 巻末総復習 | スクリプト内のデータ |
| `付録.md` | 付録 | `glossary.md` とチートシートへのリンク |

## Wikiへの掲載手順

1. このプレテキストをレビューしてマージする。
2. Wiki の各ページに、同名ファイルの中身を貼る（`Home.md` は Home ページ）。
3. ページ名はファイル名から拡張子を除いたものにする。章ページ間のリンクは `[[ページ名]]` 形式で書いてある。
4. 章を更新したら再生成し、差分のあるページだけ Wiki へ反映する。

第2章から第9章は公開版です。章を更新したら再生成し、差分のあるページだけ Wiki へ反映してください。
