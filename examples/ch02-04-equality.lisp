;;;; ch02-04-equality.lisp
;;;; 第2章 2.4節: 等価性
(format t "eq: ~S ~S ~S~%" (eq 'a 'a) (eq (list 1) (list 1)) (eq nil '()))
(format t "eql: ~S ~S ~S ~S~%" (eql 1 1) (eql 1 1.0) (eql #\a #\a) (eql #\a #\A))
(format t "equal: ~S ~S ~S~%" (equal (list 1 2) (list 1 2))
        (equal "abc" "ABC") (equal #(1 2) #(1 2)))
(format t "equalp: ~S ~S ~S ~S~%" (equalp "abc" "ABC") (equalp 1 1.0)
        (equalp #(1 2) #(1 2)) (equalp #\a #\A))
