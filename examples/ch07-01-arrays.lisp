;;;; ch07-01-arrays.lisp
;;;; 第7章 7.1節: 配列
(format t "make-array: ~S~%" (make-array 3 :initial-element 0))
(format t "vector: ~S~%" (vector 1 2 3))
(format t "aref: ~S~%" (let ((v (vector 10 20 30))) (aref v 1)))
(format t "setf-aref: ~S~%"
        (let ((v (vector 1 2 3)))
          (setf (aref v 1) 20)
          v))
(format t "2d: ~S~%"
        (let ((m (make-array '(2 3) :initial-element 0)))
          (setf (aref m 0 1) 5)
          (aref m 0 1)))
(format t "string-aref: ~S~%" (aref "abc" 1))
(format t "push-extend: ~S~%"
        (let ((v (make-array 0 :fill-pointer 0 :adjustable t)))
          (vector-push-extend 1 v)
          (vector-push-extend 2 v)
          v))
