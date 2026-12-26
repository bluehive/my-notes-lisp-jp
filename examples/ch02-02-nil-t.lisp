;;;; ch02-02-nil-t.lisp
;;;; 第2章 2.2節: NIL と T

(format t "eq nil '(): ~S~%" (eq nil '()))
(format t "listp nil: ~S~%" (listp nil))
(format t "if 0: ~S~%" (if 0 :true :false))
(format t "if empty-string: ~S~%" (if "" :true :false))
(format t "if nil: ~S~%" (if nil :true :false))
(format t "not nil: ~S~%" (not nil))
(format t "not 0: ~S~%" (not 0))
