;;;; ch02-06-conditionals.lisp
;;;; 第2章 2.6節: 条件分岐
(format t "if: ~S ~S~%" (if (> 3 2) :yes :no) (if (> 3 5) :yes :no))
(format t "when: ~S~%" (when (> 3 5) :yes))
(format t "unless: ~S~%" (unless (> 3 5) :ok))
(defun sign (x)
  (cond
    ((< x 0) :negative)
    ((= x 0) :zero)
    (t :positive)))
(format t "cond: ~S ~S ~S~%" (sign -3) (sign 0) (sign 5))
(format t "case: ~S~%" (case 2 (1 :one) (2 :two) (t :other)))
(format t "typecase: ~S~%"
        (typecase "abc" (integer :int) (string :string) (t :other)))
