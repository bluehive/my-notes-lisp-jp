;;;; ch02-01-type-predicates.lisp
;;;; 第2章 2.1節: 型判定

(format t "integerp 3: ~S~%" (integerp 3))
(format t "integerp \"3\": ~S~%" (integerp "3"))
(format t "numberp 3/2: ~S~%" (numberp 3/2))
(format t "stringp \"abc\": ~S~%" (stringp "abc"))
(format t "consp '(1 2): ~S~%" (consp '(1 2)))
(format t "consp nil: ~S~%" (consp nil))
(format t "null nil: ~S~%" (null nil))
(format t "listp nil: ~S~%" (listp nil))
(format t "typep 3 integer: ~S~%" (typep 3 'integer))
(format t "typep 3.0 integer: ~S~%" (typep 3.0 'integer))
(format t "typep \"abc\" string-or-symbol: ~S~%" (typep "abc" '(or string symbol)))
