;;;; live-function-update.lisp
;;;; 第12章: 実行中の関数を再定義する

(defun greeting ()
  "Hello")

(format t "v1: ~S~%" (greeting))

(defun greet-person (name)
  (format nil "~A, ~A" (greeting) name))

(format t "call: ~S~%" (greet-person "Lisp"))

;;; greeting を再定義する
(defun greeting ()
  "Hello, Common Lisp!")

(format t "v2: ~S~%" (greeting))
(format t "call: ~S~%" (greet-person "Lisp"))
