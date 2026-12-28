;;;; ch09-03-utilities.lisp
;;;; 第9章 9.3節: その他の実用的な機能
(format t "with-output-to-string: ~S~%"
        (with-output-to-string (out)
          (format out "a=")
          (princ 1 out)))
(format t "unwind-protect: ~S~%"
        (let ((cleaned nil))
          (unwind-protect
              :body
            (setf cleaned t))
          cleaned))
(format t "handler-case: ~S~%"
        (handler-case
            (/ 1 0)
          (division-by-zero (e)
            (format nil "error: ~A" (type-of e)))))
(format t "ignore-errors: ~S~%"
        (multiple-value-bind (value condition) (ignore-errors (/ 1 0))
          (list value (type-of condition))))
(defun positive (n)
  (if (plusp n)
      n
      (error "must be positive: ~A" n)))
(format t "positive: ~S~%" (positive 3))
(format t "destructuring: ~S~%"
        (destructuring-bind (a b &rest rest) '(1 2 3 4)
          (list a b rest)))
