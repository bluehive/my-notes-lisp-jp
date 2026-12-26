;;;; ch02-03-and-or.lisp
;;;; 第2章 2.3節: AND と OR

(format t "and: ~S~%" (and))
(format t "and 1 2 3: ~S~%" (and 1 2 3))
(format t "and 1 nil 3: ~S~%" (and 1 nil 3))
(format t "or: ~S~%" (or))
(format t "or nil 2 3: ~S~%" (or nil 2 3))
(format t "or nil nil: ~S~%" (or nil nil))
(let ((n 0))
  (format t "and short-circuit: ~S n=~S~%" (and nil (incf n)) n)
  (format t "or short-circuit: ~S n=~S~%" (or 5 (incf n)) n))
