;;;; ch01-05-numbers.lisp
;;;; 第1章 5節: 数値演算

(format t "big: ~S~%" (* 123456789 987654321))
(format t "ratio: ~S~%" (/ 1 3))
(format t "float: ~S~%" (float 1/3))
(format t "add: ~S~%" (+ 1 2 3))
(format t "reciprocal: ~S~%" (/ 4))
(format t "floor: ~S~%" (floor 17 5))
(format t "mod: ~S~%" (mod -7 3))
(format t "rem: ~S~%" (rem -7 3))
(format t "expt: ~S~%" (expt 2 100))
(format t "numeric=: ~S~%" (= 1 1.0))
