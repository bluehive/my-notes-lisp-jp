;;;; ch05-05-higher-order.lisp
;;;; 第5章 5.5節: 高階関数
(format t "mapcar: ~S ~S~%"
        (mapcar #'1+ '(1 2 3))
        (mapcar #'* '(1 2 3) '(10 20 30)))
(format t "remove-if-not: ~S~%" (remove-if-not #'evenp '(1 2 3 4 5 6)))
(format t "reduce: ~S~%" (reduce #'+ '(1 2 3 4)))
(format t "sort: ~S~%" (sort (list 3 1 2) #'<))
(format t "some-every: ~S ~S~%" (some #'evenp '(1 3 4)) (every #'evenp '(2 4 6)))
