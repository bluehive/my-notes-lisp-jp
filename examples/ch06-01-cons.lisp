;;;; ch06-01-cons.lisp
;;;; 第6章 6.1節: CONS、CAR、CDR
(format t "dotted: ~S~%" (cons 1 2))
(format t "list: ~S~%" (cons 1 (cons 2 (cons 3 nil))))
(format t "car-cdr: ~S ~S ~S ~S ~S~%"
        (car '(1 2 3)) (cdr '(1 2 3)) (car nil) (cdr nil)
        (car (cdr '(1 2 3))))
