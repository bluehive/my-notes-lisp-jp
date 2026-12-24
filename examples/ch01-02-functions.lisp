;;;; ch01-02-functions.lisp
;;;; 第1章 2節: 関数定義

(defun square (x)
  "X の 2 乗を返す。"
  (* x x))

(defun sum-and-scale (x y scale)
  "X と Y の和に SCALE を掛ける。"
  (* scale (+ x y)))

(format t "square: ~S~%" (square 7))
(format t "sum-and-scale: ~S~%" (sum-and-scale 5 10 10))
(format t "docstring: ~S~%" (documentation 'square 'function))
