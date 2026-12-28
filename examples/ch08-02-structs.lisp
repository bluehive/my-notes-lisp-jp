;;;; ch08-02-structs.lisp
;;;; 第8章 8.2節: 構造体
(defstruct point
  x
  y)
(format t "make: ~S~%" (make-point :x 1 :y 2))
(format t "pred: ~S~%" (point-p (make-point :x 1 :y 2)))
(format t "accessor: ~S~%" (point-x (make-point :x 1 :y 2)))
(defstruct point2
  (x 0)
  (y 0))
(format t "default: ~S~%" (make-point2))
