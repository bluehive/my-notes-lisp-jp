;;;; ch05-03-multiple-values.lisp
;;;; 第5章 5.3節: 複数値
(format t "floor-list: ~S~%" (multiple-value-list (floor 7 2)))
(format t "bind: ~S~%"
        (multiple-value-bind (q r) (floor 7 2)
          (format nil "q=~A r=~A" q r)))
(defun divmod (a b)
  (values (floor a b) (mod a b)))
(format t "divmod: ~S~%"
        (multiple-value-bind (q r) (divmod 17 5)
          (list q r)))
(format t "nth-value: ~S~%" (nth-value 1 (floor 7 2)))
