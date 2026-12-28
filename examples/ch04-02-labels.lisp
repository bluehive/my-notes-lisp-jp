;;;; ch04-02-labels.lisp
;;;; 第4章 4.2節: LABELS
(format t "labels: ~S~%"
        (labels ((double (x) (* x 2)))
          (double 21)))
(format t "fact: ~S~%"
        (labels ((fact (n)
                   (if (<= n 1)
                       1
                       (* n (fact (1- n))))))
          (fact 5)))
(format t "mutual: ~S~%"
        (labels ((even-number-p (n)
                   (if (zerop n) t (odd-number-p (1- n))))
                 (odd-number-p (n)
                   (if (zerop n) nil (even-number-p (1- n)))))
          (even-number-p 10)))
(format t "flet: ~S~%"
        (flet ((double (x) (* x 2)))
          (double 21)))
