;;;; ch03-01-dolist-dotimes.lisp
;;;; 第3章 3.1節: DOLIST と DOTIMES
(dolist (x '(1 2 3))
  (format t "~A " (* x x)))
(format t "~%")
(format t "dolist-result: ~S~%"
        (dolist (x '(1 2 3) :done)
          (format t "~A " x)))
(format t "~%")
(format t "dolist-return: ~S~%"
        (dolist (x '(1 2 3 4))
          (when (evenp x)
            (return x))))
(dotimes (i 3)
  (format t "~A " i))
(format t "~%")
(format t "dotimes-sum: ~S~%"
        (let ((sum 0))
          (dotimes (i 5 sum)
            (incf sum i))))
