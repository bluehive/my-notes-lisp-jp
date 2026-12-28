;;;; ch06-02-list-operations.lisp
;;;; 第6章 6.2節: リスト操作
(format t "list: ~S~%" (list 1 2 3))
(format t "length: ~S~%" (length '(a b c)))
(format t "append: ~S~%" (append '(1 2) '(3 4)))
(format t "nth: ~S ~S~%" (nth 1 '(a b c)) (nth 10 '(a b c)))
(format t "nthcdr: ~S~%" (nthcdr 1 '(a b c)))
(format t "last: ~S~%" (last '(1 2 3)))
(format t "member: ~S ~S~%"
        (member 2 '(1 2 3))
        (member "b" '("a" "b") :test #'equal))
(format t "list-length: ~S~%" (list-length '(a b)))
