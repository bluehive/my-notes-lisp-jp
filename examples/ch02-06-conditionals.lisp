;;;; ch02-06-conditionals.lisp
;;;; 第2章 2.6節: 条件分岐

(format t "if true: ~S~%" (if (> 3 2) :yes :no))
(format t "if false: ~S~%" (if (> 3 5) :yes :no))
(format t "when: ~S~%" (when (> 3 2) (format t "yes~%")))
(format t "unless: ~S~%" (unless (> 3 5) :ok))
(dolist (x '(-1 0 5))
  (format t "cond ~S: ~S~%" x
          (cond ((< x 0) :negative)
                ((= x 0) :zero)
                (t :positive))))
(format t "case 2: ~S~%"
        (case 2 (1 :one) (2 :two) (t :other)))
(format t "string= branch: ~S~%"
        (cond ((string= "b" "a") :a)
              ((string= "b" "b") :b)
              (t :other)))
(format t "typecase: ~S~%"
        (typecase "abc" (integer :int) (string :string) (t :other)))
