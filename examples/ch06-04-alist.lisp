;;;; ch06-04-alist.lisp
;;;; 第6章 6.4節: 連想リスト
(defparameter *ages*
  '((:alice . 30)
    (:bob . 25)
    (:carol . 35)))
(format t "assoc: ~S ~S ~S~%"
        (assoc :bob *ages*)
        (cdr (assoc :bob *ages*))
        (assoc :dave *ages*))
(format t "assoc-string: ~S~%"
        (assoc "b" '(("a" . 1) ("b" . 2)) :test #'equal))
(format t "acons: ~S~%" (acons :dave 40 *ages*))
