;;;; ch02-04-equality.lisp
;;;; 第2章 2.4節: EQ、EQL、EQUAL、EQUALP

(format t "eq 'a 'a: ~S~%" (eq 'a 'a))
(format t "eq (list 1) (list 1): ~S~%" (eq (list 1) (list 1)))
(format t "eq nil '(): ~S~%" (eq nil '()))
(format t "eql 1 1: ~S~%" (eql 1 1))
(format t "eql 1 1.0: ~S~%" (eql 1 1.0))
(format t "eql #\\a #\\a: ~S~%" (eql #\a #\a))
(format t "eql #\\a #\\A: ~S~%" (eql #\a #\A))
(format t "equal (list 1 2) (list 1 2): ~S~%" (equal (list 1 2) (list 1 2)))
(format t "equal \"abc\" \"ABC\": ~S~%" (equal "abc" "ABC"))
(format t "equal vectors: ~S~%" (equal #(1 2) #(1 2)))
(format t "equalp \"abc\" \"ABC\": ~S~%" (equalp "abc" "ABC"))
(format t "equalp 1 1.0: ~S~%" (equalp 1 1.0))
(format t "equalp vectors: ~S~%" (equalp #(1 2) #(1 2)))
(format t "equalp #\\a #\\A: ~S~%" (equalp #\a #\A))
