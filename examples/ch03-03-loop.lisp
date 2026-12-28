;;;; ch03-03-loop.lisp
;;;; 第3章 3.3節: LOOP
(format t "simple-loop: ~S~%"
        (let ((i 0))
          (loop
            (incf i)
            (when (= i 3)
              (return i)))))
(format t "collect: ~S~%" (loop for x in '(1 2 3) collect (* x 2)))
(format t "sum-to: ~S~%" (loop for i from 1 to 5 sum i))
(format t "sum-below: ~S~%" (loop for i from 1 below 5 sum i))
