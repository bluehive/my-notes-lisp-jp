;;;; ch02-01-type-predicates.lisp
;;;; 第2章 2.1節: 型判定
(format t "integerp: ~S ~S~%" (integerp 3) (integerp "3"))
(format t "numberp: ~S~%" (numberp 3/2))
(format t "stringp: ~S~%" (stringp "abc"))
(format t "consp: ~S ~S~%" (consp '(1 2)) (consp nil))
(format t "null: ~S~%" (null nil))
(format t "typep: ~S ~S ~S~%" (typep 3 'integer) (typep 3.0 'integer)
        (typep "abc" '(or string symbol)))
(format t "listp-nil: ~S~%" (listp nil))
(format t "vectorp-string: ~S~%" (vectorp "abc"))
(format t "functionp: ~S ~S~%" (functionp 'car) (functionp #'car))
