;;;; slime-demo.lisp
;;;; 第11章: REPL 駆動開発のための小さな題材

;;; 1. 数値計算
(defun square (x)
  (* x x))

(defun average (a b)
  (/ (+ a b) 2))

;;; 2. リスト操作
(defun sum-list (xs)
  (reduce #'+ xs :initial-value 0))

(defun keep-even (xs)
  (remove-if-not #'evenp xs))

;;; 3. 文字列処理
(defun join-with (sep words)
  "WORDS を SEP でつないだ文字列を返す。WORDS が空なら空文字列。"
  (if (null words)
      ""
      (reduce (lambda (a b) (concatenate 'string a sep b)) words)))

(defun shout (s)
  (concatenate 'string (string-upcase s) "!"))

;;; 4. データ構造の変更
(defun make-user (name age)
  (list :name name :age age))

;;; 前提: :age のキーが存在し、その値が数値であること
(defun birthday (user)
  (incf (getf user :age)))

;;; 5. 関数の再定義
(defun greeting ()
  "Hello")

(format t "square: ~S~%" (square 7))
(format t "average: ~S~%" (average 3 4))
(format t "sum-list: ~S~%" (sum-list '(1 2 3 4)))
(format t "keep-even: ~S~%" (keep-even '(1 2 3 4 5 6)))
(format t "join-with: ~S~%" (join-with ", " '("a" "b" "c")))
(format t "shout: ~S~%" (shout "hello"))

(let ((user (make-user "Alice" 30)))
  (birthday user)
  (format t "user: ~S~%" user))

(format t "greeting v1: ~S~%" (greeting))

(defun greeting ()
  "Hello, Common Lisp!")

(format t "greeting v2: ~S~%" (greeting))
