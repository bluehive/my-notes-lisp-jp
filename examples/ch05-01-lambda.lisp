;;;; ch05-01-lambda.lisp
;;;; 第5章 5.1節: LAMBDA
(format t "funcall-lambda: ~S~%" (funcall (lambda (x) (* x x)) 7))
(format t "functionp: ~S ~S ~S~%"
        (functionp (lambda (x) x))
        (functionp #'(lambda (x) x))
        (functionp (function (lambda (x) x))))
(format t "no-args: ~S~%" (funcall (lambda () :hello)))
