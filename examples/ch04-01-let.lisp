;;;; ch04-01-let.lisp
;;;; 第4章 4.1節: LET と LET*
(format t "let: ~S~%" (let ((x 1) (y 2)) (+ x y)))
(format t "let-star: ~S~%" (let* ((x 1) (y (1+ x))) (list x y)))
(format t "let-outer: ~S~%"
        (let ((x 10))
          (let ((x 1)
                (y x))
            (list x y))))
(format t "let-no-init: ~S~%" (let (x) x))
