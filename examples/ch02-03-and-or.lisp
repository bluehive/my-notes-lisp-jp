;;;; ch02-03-and-or.lisp
;;;; 第2章 2.3節: AND と OR
(format t "and: ~S ~S ~S~%" (and) (and 1 2 3) (and 1 nil 3))
(format t "or: ~S ~S ~S~%" (or) (or nil 2 3) (or nil nil))
(format t "not: ~S ~S~%" (not nil) (not 0))
