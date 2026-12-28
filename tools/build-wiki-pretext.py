#!/usr/bin/env python3
"""chapters/ の本文から、SQ3R 構成の Wiki 掲載用プレテキスト (wiki/) を生成する。

正本は chapters/*.md と glossary.md。wiki/*.md は生成物なので直接編集せず、
本文は chapters/ 側、Question / Recite / Review はこのスクリプトのデータを直して
再生成する。

使い方: リポジトリのルートで `python3 tools/build-wiki-pretext.py`
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REPO_URL = "https://github.com/bluehive/my-notes-lisp-jp"

# (章ファイル, Wikiページ名, 一覧用の内容, 状態, Question, Recite{節見出し: 1行}, Review[(問い, 答え)])
CHAPTERS = [
    (
        "01-basics.md", "01-基本", "変数と定数、関数定義、代入と SETF、入出力、数値、文字列", "公開",
        [
            "defvar と defparameter は、再読み込みしたときの振る舞いがどう違うか",
            "関数の戻り値は、return を書かなくてもどう決まるか",
            "(/ 7 2) はなぜ 3 でも 3.5 でもないのか",
        ],
        {
            "1. 変数と定数": "defvar は既存の値を保ち、defparameter は上書きし、defconstant は定数",
            "2. 関数定義": "defun の戻り値は最後の式の値",
            "3. 代入と SETF": "setf は変数だけでなく「場所」一般へ代入できる",
            "4. 入出力": "format の ~A は人間向け、~S は読み戻せる形",
            "5. 数値演算": "/ は有理数を返し、浮動小数とは区別される",
            "6. 文字列操作": "文字列は文字のベクタで、subseq の終端は含まない",
        },
        [
            ("ファイルを再読み込みしても値を保ちたいグローバル変数は、defvar と defparameter のどちらで定義するか。",
             "defvar。defparameter は再評価のたびに初期値で上書きする（1節）。"),
            ("(setf (car xs) 0) のように変数以外へ代入できるのはなぜか。",
             "setf は「場所（place）」一般への代入だから（3節）。"),
            ("(/ 7 2) の結果と型は何か。",
             "7/2 という有理数。浮動小数にしたいときは (/ 7.0 2) のように書く（5節）。"),
        ],
    ),
    (
        "02-logic-and-equality.md", "02-論理と等価性", "型判定、NIL と T、AND と OR、等価性、BLOCK と PROGN、条件分岐", "ドラフト",
        [
            "0 や空文字列は、Common Lisp では真か偽か",
            "eq、eql、equal、equalp は何がどう違うのか",
            "文字列で分岐するとき、case が向かないのはなぜか",
        ],
        {
            "2.1 型判定": "型述語は名前の末尾に p が付く",
            "2.2 NIL と T": "偽は NIL だけ。NIL 以外はすべて真",
            "2.3 AND と OR": "and は最初の NIL、or は最初の非 NIL をそのまま返す",
            "2.4 等価性: EQ、EQL、EQUAL、EQUALP": "等価性は eq から equalp まで4段階。文字列の中身は equal",
            "2.5 BLOCK と PROGN": "progn は順次評価、block と return-from は名前付きの脱出",
            "2.6 条件分岐": "分岐は if、when、unless、cond、case、typecase を用途で選ぶ",
        },
        [
            ("(if 0 :yes :no) はどちらを返すか。",
             ":YES。偽は NIL だけなので 0 は真（2.2節）。"),
            ("(equal \"LISP\" \"lisp\") と (equalp \"LISP\" \"lisp\") の結果は。",
             "equal は NIL（大文字小文字を区別する）、equalp は T（2.4節）。"),
            ("case で文字列をキーにできないのはなぜか。代わりは何か。",
             "case は eql で比べるため。cond と string= を使う（2.6節）。"),
        ],
    ),
    (
        "03-looping.md", "03-反復処理", "DOLIST、DOTIMES、DO、LOOP", "ドラフト",
        [
            "リストを回す、回数を回す、条件で回す。それぞれ最初に思い浮かべる形は何か",
            "loop の単純な形と拡張した形は、どう見分けるか",
            "繰り返しの途中から値を返して抜けるにはどうするか",
        ],
        {
            "3.1 DOLIST と DOTIMES": "dolist はリスト、dotimes は回数の繰り返し",
            "3.2 DO": "do は初期値・更新・終了条件を1か所に書く",
            "3.3 LOOP": "loop には単純な形と、for や collect を使う拡張した形がある",
            "3.4 繰り返しの値を返す": "繰り返しは暗黙の block nil に囲まれるので return で抜けられる",
        },
        [
            ("リストの要素を順に処理するだけなら、loop より先に何を検討するか。",
             "dolist。回数なら dotimes（3.1節）。"),
            ("do の3つの部分（変数束縛、終了条件、本体）はそれぞれ何を決めるか。",
             "初期値と更新式、終わる条件と戻り値、毎回の処理（3.2節）。"),
            ("外側のブロックまで一度に抜けたいとき、return の代わりに何を使うか。",
             "名前付き block と return-from（3.4節）。"),
        ],
    ),
    (
        "04-local-variables-and-functions.md", "04-ローカル変数と関数", "LET と LET*、LABELS、スコープと束縛", "ドラフト",
        [
            "let と let* で、後の束縛が前の束縛を見られるのはどちらか",
            "再帰するローカル関数は、なぜ labels で書くのか",
            "束縛を作ることと、値を書き換えることはどう違うか",
        ],
        {
            "4.1 LET と LET*": "let は並行、let* は順次に束縛を作る",
            "4.2 LABELS": "ローカル関数は labels。再帰・相互再帰も labels",
            "4.3 スコープと束縛": "原則はレキシカルスコープ。特殊変数だけダイナミック",
        },
        [
            ("(let ((x 1) (y (+ x 1))) y) が外側の x を参照してしまうのはなぜか。",
             "let は並行束縛で、初期化式からは同じ let の束縛が見えないため。順次にしたいときは let*（4.1節）。"),
            ("クロージャが作れるのは、どのスコープの性質によるか。",
             "レキシカルスコープ。関数が定義時の束縛を保持する（4.3節）。"),
            ("setf で代入しても新しい束縛ができないとはどういうことか。",
             "setf は既存の束縛の値を変えるだけ。束縛の範囲は let や引数が決める（4.3節）。"),
        ],
    ),
    (
        "05-functions.md", "05-関数の応用", "LAMBDA、関数の引数、Multiple Values、APPLY と FUNCALL、高階関数", "ドラフト",
        [
            "関数を値として渡すとき、#' は何をしているのか",
            "複数の値を返す関数と、リストを返す関数はどう違うか",
            "funcall と apply は、引数の渡し方がどう違うか",
        ],
        {
            "5.1 LAMBDA": "lambda は名前のない関数。#' は function の省略形",
            "5.2 関数の引数": "引数は &optional、&rest、&key で柔軟に書ける",
            "5.3 複数値（Multiple Values）": "複数値は values で返し、multiple-value-bind で受け取る",
            "5.4 APPLY と FUNCALL": "funcall は引数を並べ、apply は最後のリストを展開する",
            "5.5 高階関数（MAPCAR など）": "mapcar や reduce は、処理そのものを関数として渡す",
        },
        [
            ("(mapcar #'+ '(1 2) '(10 20)) の結果は。",
             "(11 22)。mapcar は複数リストを並行に処理できる（5.5節）。"),
            ("(floor 10 3) の商と余りを両方受け取る書き方は。",
             "multiple-value-bind で受ける。主値だけなら普通の代入でよい（5.3節）。"),
            ("sort に渡したリストが書き換わるのはなぜか。残したいときはどうするか。",
             "sort は破壊的だから。copy-seq で複製してから渡す（5.5節）。"),
        ],
    ),
    (
        "06-lists.md", "06-リスト", "CONS、CAR、CDR、リスト操作、PUSH と POP、連想リスト", "ドラフト",
        [
            "リストは、実際にはどんな構造をつないだものか",
            "reverse と nreverse は、元のリストへの影響がどう違うか",
            "連想リストが向く場面と、ハッシュテーブルへ替える目安は何か",
        ],
        {
            "6.1 CONS、CAR、CDR": "リストはコンスセルを cdr でつないだ構造で、終端は NIL",
            "6.2 リスト操作": "リスト操作は、破壊的かどうかを意識して選ぶ",
            "6.3 PUSH、POP、REVERSE": "push と pop は変数の値を更新する。nreverse は破壊的",
            "6.4 連想リスト（Association List）": "連想リストは assoc で引く。文字列キーには :test #'equal",
        },
        [
            ("(cdr '(1 2 3)) と (cddr '(1 2 3)) はそれぞれ何か。",
             "(2 3) と (3)。car と cdr の合成で深い位置を取る（6.1節）。"),
            ("push が関数ではなくマクロである必要があるのはなぜか。",
             "変数の値を更新する（場所へ代入する）ため（6.3節）。"),
            ("文字列をキーにした連想リストで assoc が引けないとき、何を疑うか。",
             "既定の比較が eql であること。:test #'equal を指定する（6.4節）。"),
        ],
    ),
    (
        "07-sequences.md", "07-シーケンス", "配列、シーケンス操作、キーワード引数", "ドラフト",
        [
            "リストとベクタに共通して使える操作は、どんな名前でまとめられているか",
            "文字列は、シーケンスとして見ると何の列か",
            "キーワード引数の名前を間違えたら、何が起きるか",
        ],
        {
            "7.1 配列": "配列は make-array で作り aref で引く。1次元配列がベクタ",
            "7.2 シーケンス操作": "リストとベクタはシーケンスとして共通の関数で扱える",
            "7.3 キーワード引数": "受け付けるキーワードは関数ごとに決まっている",
        },
        [
            ("#(1 2 3) と '(1 2 3) は、どちらがベクタでどちらがリストか。",
             "#(...) がベクタ、'(...) がリスト。どちらもシーケンス（7.1、7.2節）。"),
            ("(subseq \"abcdef\" 1 4) の結果は。終端の扱いは。",
             "\"bcd\"。終端の位置は含まない（7.3節）。"),
            ("知らないキーワード引数を渡したとき、黙って無視されるか。",
             "通常はエラーになる。無視するのは &allow-other-keys を受け付ける形のときだけ（7.3節）。"),
        ],
    ),
    (
        "08-data-structures.md", "08-データ構造", "ハッシュテーブル、構造体、CLOS", "ドラフト",
        [
            "文字列をキーにするハッシュテーブルで、最初に指定すべきものは何か",
            "defstruct を1つ書くと、何が自動で作られるか",
            "CLOS のメソッドは、クラスではなく何に属するのか",
        ],
        {
            "8.1 ハッシュテーブル": "make-hash-table の :test に比較方法を指定する",
            "8.2 構造体": "defstruct はコンストラクタ・述語・アクセサを自動で作る",
            "8.3 CLOS": "CLOS は defclass と defgeneric / defmethod で振る舞いを定義する",
        },
        [
            ("gethash が2つの値を返すのはなぜか。",
             "値と、キーが存在したかどうかを区別するため。NIL を値として保存した場合と見分けられる（8.1節）。"),
            ("構造体と CLOS クラスは、どちらを先に検討するか。",
             "単純なレコードなら構造体。継承や総称関数が要るなら CLOS（8.2、8.3節）。"),
            (":before メソッドと :after メソッドは、親子でどちらが先に呼ばれるか。",
             ":before は子から親へ、:after は親から子へ（8.3節）。"),
        ],
    ),
    (
        "09-other.md", "09-その他", "ファイル入出力、パッケージ、その他の実用的な機能", "ドラフト",
        [
            "ファイルを開いたら、閉じ忘れを防ぐ書き方は何か",
            "パッケージの公開シンボルと非公開シンボルは、表記がどう違うか",
            "エラーで止めずに回復したいとき、最初に思い浮かべる形は何か",
        ],
        {
            "9.1 ファイル入出力": "ファイルは with-open-file。抜けると自動で閉じる",
            "9.2 パッケージ": "パッケージは defpackage と in-package。公開は :、非公開は ::",
            "9.3 その他の実用的な機能": "with-output-to-string、unwind-protect、handler-case を押さえる",
        },
        [
            ("read-line と read は、読む単位がどう違うか。",
             "read-line は行、read は S 式を読む（9.1節）。"),
            ("他パッケージの非公開シンボルを :: で参照するのが避けられる理由は。",
             "公開されていない内部実装に依存することになるため（9.2節）。"),
            ("unwind-protect が保証するのは何か。",
             "本体がどう終わっても、後始末の式が実行されること（9.3節）。"),
        ],
    ),
    (
        "10-emacs-and-slime.md", "10-EmacsとSLIME", "Emacs と SLIME の仕組み、基本操作", "公開",
        [
            "C-c C-c、C-c C-k、C-c C-l は、送る範囲と方法がどう違うか",
            "ソースバッファと REPL バッファで、同じキーの意味が変わる例は何か",
            "キーの割り当てを確かめる一番確実な方法は何か",
        ],
        {
            "10.1 SLIME とは": "SLIME は Emacs から実行中の Lisp へ接続する拡張",
            "10.2 動作確認環境と設定例": "キー操作は版と設定で変わる。確認環境を先に押さえる",
            "10.3 基本操作": "評価は範囲で選ぶ。1フォームは C-c C-c、ファイルは C-c C-k",
            "10.4 バージョンと設定による違い": "実際のキーは C-h k で確認する",
        },
        [
            ("関数を1つ書き換えて送るだけなら、どのキーか。",
             "C-c C-c（そのフォームのコンパイル）。ファイル全体なら C-c C-k（10.3節）。"),
            ("REPL バッファの C-c C-c は何をするか。",
             "実行の中断（slime-interrupt）。ソースバッファとは意味が違う（10.4節）。"),
            ("定義へ飛んでから元の場所へ戻るキーは。",
             "M-. で移動し、M-, で戻る（10.3節）。"),
        ],
    ),
    (
        "11-repl-driven-development.md", "11-REPL駆動開発", "REPL 駆動開発の進め方と評価コマンドの違い", "公開",
        [
            "ファイルを保存することと、Lisp へ反映することはどう違うか",
            "REPL での確認とテストは、役割がどう違うか",
            "小さく書いて送って確かめる循環は、なぜ速いのか",
        ],
        {
            "11.1 従来型の開発との違い": "REPL 駆動開発は、実行中の Lisp と対話しながら育てる進め方",
            "11.2 開発サイクル": "小さな関数を書いては送り、呼んで確かめる",
            "11.3 評価コマンドの違い": "C-c C-c は1フォーム、C-M-x は評価、C-c C-k はファイル全体",
            "11.4 実践例": "数値・リスト・文字列・データ構造を、その場で試しながら組み立てる",
            "11.5 テストを実行する": "REPL は試す場所、テストは再現可能に確認する場所",
        },
        [
            ("保存したのに結果が変わらないとき、まず疑うことは。",
             "Lisp へ送っていないこと。保存と反映は別の操作（11.3節）。"),
            ("C-c C-l と C-c C-k の違いは。",
             "C-c C-l はファイルのロード、C-c C-k はコンパイルしてからロード（11.3節）。"),
            ("REPL で確かめたあとにテストを流す意味は。",
             "決まった入力への出力を再現可能に確認し、既存サンプルの破壊に気づくため（11.5節）。"),
        ],
    ),
    (
        "12-live-programming.md", "12-ライブプログラミング", "実行中の関数とデータを変更するライブプログラミング", "公開",
        [
            "関数を再定義したら、呼び出し側のコードは書き換えが必要か",
            "再読み込みで値が残る変数と、上書きされる変数はどう見分けるか",
            "状態が分からなくなったら、最後の手段は何か",
        ],
        {
            "12.1 ライブプログラミングとは": "ライブプログラミングは、状態を保ったまま中身を変更して確かめるスタイル",
            "12.2 実践例1: 関数のライブ更新": "再定義した関数は、通常の呼び出しでは新しい定義が使われる",
            "12.3 実践例2: ライブカウンター": "状態はセッションに残る。defvar は保ち、defparameter は上書きする",
            "12.4 実践例3: データの対話的な探索": "実行中のデータをその場で覗きながら理解する",
            "12.5 実践例4: 段階的に組み立てる": "小さな部品を送っては確かめ、段階的に組み立てる",
            "12.6 注意点": "保存だけでは反映されない。混乱したら REPL を再起動する",
        },
        [
            ("マクロを変更したのに利用側の結果が変わらないのはなぜか。",
             "利用側は展開済みだから。再コンパイルが必要（12.6節）。"),
            ("defvar で定義したカウンタが再読み込み後も残るのはなぜか。",
             "defvar は既に値があれば上書きしないため（12.3、12.6節）。"),
            ("スロット名を変えるような変更が危険な理由は。",
             "既存インスタンスなど実行中の状態と新しい定義の間に不整合が起きるため（12.6節）。"),
        ],
    ),
]

FINAL_REVIEW = [
    ("defvar と defparameter は、再読み込み時の振る舞いがどう違うか。（第1、12章）",
     "defvar は既存の値を保ち、defparameter は初期値で上書きする。"),
    ("偽になる値はどれか。0、空文字列、NIL、空リスト。（第2章）",
     "NIL と空リスト（同じもの）だけ。0 と空文字列は真。"),
    ("文字列の中身が等しいか比べる述語は。（第2章）",
     "equal。大文字小文字を区別しないなら equalp。"),
    ("let と let* の使い分けは。（第4章）",
     "後の束縛が前の束縛を参照するなら let*。独立なら let。"),
    ("複数値を返す関数から、主値以外も受け取る書き方は。（第5章）",
     "multiple-value-bind で受ける。"),
    ("リストを破壊的に並べ替える関数と、元のリストを守る方法は。（第5、6章）",
     "sort や nreverse は破壊的。copy-seq で複製してから渡す。"),
    ("文字列をキーにするハッシュテーブルで指定するものは。（第8章）",
     "make-hash-table の :test #'equal。"),
    ("ファイルを開いて確実に閉じる書き方は。（第9章）",
     "with-open-file。ブロックを抜けると自動で閉じる。"),
    ("C-c C-c、C-c C-k、C-c C-l の違いは。（第10、11章）",
     "1フォームのコンパイル、ファイルのコンパイルとロード、ファイルのロード。"),
    ("保存したのに反映されないとき、最初に確認することは。（第11、12章）",
     "Lisp へ送る操作をしたかどうか。保存と反映は別。"),
]

# 逆引き表（症状 → 章）
REVERSE_INDEX = [
    ("再読み込みで変数の値が消えた／残った", "01-基本、12-ライブプログラミング"),
    ("0 が真になって驚いた", "02-論理と等価性"),
    ("文字列の比較が NIL になる", "02-論理と等価性"),
    ("let の中で前の束縛が見えない", "04-ローカル変数と関数"),
    ("関数を引数として渡したい", "05-関数の応用"),
    ("元のリストが書き換わっていた", "05-関数の応用、06-リスト"),
    ("assoc で文字列キーが引けない", "06-リスト"),
    ("知らないキーワード引数でエラー", "07-シーケンス"),
    ("gethash の値が NIL なのに存在するか分からない", "08-データ構造"),
    ("他パッケージのシンボルが見えない", "09-その他"),
    ("キーが説明と違う動きをする", "10-EmacsとSLIME"),
    ("保存したのに結果が変わらない", "11-REPL駆動開発、12-ライブプログラミング"),
]


WIKI_BY_SRC = {src: page for src, page, *_ in CHAPTERS}
SUMMARY_HEADING = re.compile(r"^## (?:\d+\.\d+ )?(まとめ|演習|まとめと演習|参考)\s*$")


def strip_frontmatter(text):
    if text.startswith("---\n"):
        end = text.find("\n---\n", 4)
        if end != -1:
            return text[end + 5:].lstrip("\n")
    return text


def rewrite_links(line):
    def repl(m):
        label, target = m.group(1), m.group(2)
        if target in WIKI_BY_SRC:
            return f"[[{WIKI_BY_SRC[target]}]]"
        if target.startswith("../"):
            return f"[{label}]({REPO_URL}/blob/main/{target[3:]})"
        return m.group(0)

    return re.sub(r"\[([^\]]+)\]\(([^)]+)\)", repl, line)


def question_block(questions):
    lines = ["> この章の問い (Question) ― 読み始める前に自分で答えてみてください", ">"]
    lines += [f"> - {q}" for q in questions]
    return lines + [""]


def review_block(review):
    lines = ["**この章の確認 (Review)**", ""]
    for i, (q, _a) in enumerate(review, 1):
        lines.append(f"{i}. {q}")
    lines += ["", "<details>", "<summary>答え</summary>", ""]
    for i, (_q, a) in enumerate(review, 1):
        lines.append(f"{i}. {a}")
    lines += ["", "</details>", ""]
    return lines


def build_chapter(src, page, _desc, _status, questions, recite, review):
    text = strip_frontmatter((ROOT / "chapters" / src).read_text(encoding="utf-8"))
    out = []
    current = None          # 現在の ## 節見出し
    recite_done = set()
    review_done = False
    in_fence = False
    title_done = False

    def flush_recite():
        if current in recite and current not in recite_done:
            out.append(f"- 暗唱 (Recite): {recite[current]}")
            out.append("")
            recite_done.add(current)

    for line in text.splitlines():
        if line.startswith("```"):
            in_fence = not in_fence
        if not in_fence and line.startswith("# ") and not title_done:
            out.append(line)
            out.append("")
            out += question_block(questions)
            title_done = True
            continue
        if not in_fence and line.startswith("## "):
            flush_recite()
            if SUMMARY_HEADING.match(line) and not review_done:
                out += review_block(review)
                review_done = True
            current = line[3:].strip()
        out.append(rewrite_links(line))

    flush_recite()
    if not review_done:
        out += review_block(review)
    missing = set(recite) - recite_done
    if missing:
        raise SystemExit(f"{src}: Recite の節見出しが本文に見つかりません: {sorted(missing)}")
    out += ["", "---", "", "[[Home]] に戻る", ""]
    return "\n".join(out)


def build_home():
    rows = "\n".join(
        f"| {page.split('-')[0]} | [[{page}]] | {desc} | {status} |"
        for _src, page, desc, status, *_ in CHAPTERS
    )
    reverse = "\n".join(f"| {symptom} | {where} |" for symptom, where in REVERSE_INDEX)
    return f"""# Common Lisp 日本語ノート

Common Lisp を日本語で学ぶための独立した解説・学習ノートです。
英語の入門資料を参考にしていますが、逐語訳ではありません。
技術的な概念と学習上の要点を、日本語の読者向けに再構成し、独自の文章と独自のコード例でまとめています。

対象読者は、Common Lisp を学び始めた日本語話者、Python など他の言語の経験がある人、
構文の一覧ではなく「なぜその機能があるのか」を知りたい人です。

## SQ3Rでの読み方

この資料は SQ3R (Survey-Question-Read-Recite-Review) の順で読むことを想定しています。

- Survey (見渡す): このページの全体地図と逆引き表を眺め、姿をつかむ (5分程度)。
- Question (問う): 各章の冒頭の問いに、自分なりの答えを立ててから読む。
- Read (読む): 本文とコード例を読む。コードは REPL で実際に評価してみる。
- Recite (暗唱): 節末尾の1行を、何も見ずに言えるかを確かめる。
- Review (確認): 章末の確認と [[巻末総復習]] で、間隔を空けて再訪する。

| コース | 読み方 | 目安 (実測ではなく目安) |
| --- | --- | --- |
| 通読コース | 第1章から第12章まで順に読む | 1章15分程度を目安に、数日に分ける |
| 実践コース | 先に [[10-EmacsとSLIME]] と [[11-REPL駆動開発]] を読み、REPL を用意してから第1章へ戻る | 環境があれば最初の一歩が速い |
| 辞書コース | 下の逆引き表から対象の章だけを開く | 対象節のみ |

第2章から第9章はドラフトです。内容の確認とレビューを経て更新します。
ドラフト章のコード例は本文中にだけ置いてあり、`examples/` と `tests/` への分離はまだ行っていません。
動作確認は SBCL 2.2.9、Emacs 29.3 と SLIME 2.32 のキーマップで行っています。

逆引き表 (症状 → 章):

| 症状 | 章 |
| --- | --- |
{reverse}

## 章一覧

| 章 | ページ | 内容 | 状態 |
| --- | --- | --- | --- |
{rows}

## その他

- [[巻末総復習]] ― 全章を通した確認10問と再訪チェックリスト
- [[付録]] ― チートシートへのリンクと用語集

本文の正本はリポジトリの `chapters/` です。この Wiki はそこから生成した掲載用テキストです。
ライセンスは BSD 2-Clause License です。参考資料の扱いはリポジトリの `NOTICE.md` と `SOURCES.md` を参照してください。
"""


def build_final_review():
    lines = [
        "# 巻末総復習",
        "",
        "全章を通した確認です。答えを見る前に、声に出して答えてみてください。",
        "間違えた問題は、答えの末尾にある章へ戻って読み直します。",
        "",
    ]
    for i, (q, _a) in enumerate(FINAL_REVIEW, 1):
        lines.append(f"{i}. {q}")
    lines += ["", "<details>", "<summary>答え</summary>", ""]
    for i, (_q, a) in enumerate(FINAL_REVIEW, 1):
        lines.append(f"{i}. {a}")
    lines += [
        "",
        "</details>",
        "",
        "## 再訪チェックリスト",
        "",
        "- [ ] 1日後: この10問をもう一度、答えを見ずに解く",
        "- [ ] 1週間後: 間違えた問題の章だけ、Question から読み直す",
        "- [ ] 1か月後: 逆引き表の症状から、該当する章を即答できるか確かめる",
        "",
        "---",
        "",
        "[[Home]] に戻る",
        "",
    ]
    return "\n".join(lines)


def build_appendix():
    glossary = strip_frontmatter((ROOT / "glossary.md").read_text(encoding="utf-8")).rstrip()
    # 用語集の H1 は付録内の見出しに下げる
    glossary = glossary.replace("# 用語集", "## 用語集", 1)
    return f"""# 付録

## チートシート

キー操作と手順の一覧は、リポジトリ側にあります。

- [Emacs 基本キー操作]({REPO_URL}/blob/main/cheatsheets/emacs-basics.md)
- [SLIME チートシート]({REPO_URL}/blob/main/cheatsheets/slime-cheatsheet.md)
- [REPL ワークフロー]({REPO_URL}/blob/main/cheatsheets/repl-workflow.md)

実行可能なサンプルは `examples/`、検証は `tests/` にあります。

{glossary}

---

[[Home]] に戻る
"""


def build_readme():
    pages = "\n".join(
        f"| `{page}.md` | {page} | `chapters/{src}` |"
        for src, page, *_ in CHAPTERS
    )
    return f"""---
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
{pages}
| `巻末総復習.md` | 巻末総復習 | スクリプト内のデータ |
| `付録.md` | 付録 | `glossary.md` とチートシートへのリンク |

## Wikiへの掲載手順

1. このプレテキストをレビューしてマージする。
2. Wiki の各ページに、同名ファイルの中身を貼る（`Home.md` は Home ページ）。
3. ページ名はファイル名から拡張子を除いたものにする。章ページ間のリンクは `[[ページ名]]` 形式で書いてある。
4. 章を更新したら再生成し、差分のあるページだけ Wiki へ反映する。

第2章から第9章はドラフトです。Wiki に載せる場合も、その旨は本文冒頭に残ります。
"""


def main():
    wiki = ROOT / "wiki"
    wiki.mkdir(exist_ok=True)
    written = []
    for chapter in CHAPTERS:
        page = chapter[1]
        path = wiki / f"{page}.md"
        path.write_text(build_chapter(*chapter), encoding="utf-8")
        written.append(path.name)
    for name, text in [
        ("Home.md", build_home()),
        ("巻末総復習.md", build_final_review()),
        ("付録.md", build_appendix()),
        ("README.md", build_readme()),
    ]:
        (wiki / name).write_text(text, encoding="utf-8")
        written.append(name)
    print(f"{len(written)} files written to wiki/")
    for name in written:
        print(f"  wiki/{name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
