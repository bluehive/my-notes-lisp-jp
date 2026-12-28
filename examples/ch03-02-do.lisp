;;;; ch03-02-do.lisp
;;;; 第3章 3.2節: DO
(format t "do-sum: ~S~%"
        (do ((i 0 (1+ i))
             (sum 0 (+ sum i)))
            ((= i 5) sum)))
(format t "do-swap: ~S~%"
        (do ((a 1 b)
             (b 2 a)
             (n 0 (1+ n)))
            ((= n 1) (list a b))))
