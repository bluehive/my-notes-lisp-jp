;;;; ch05-04-apply-funcall.lisp
;;;; 第5章 5.4節: APPLY と FUNCALL
(format t "funcall: ~S~%" (let ((f #'list)) (funcall f 1 2 3)))
(format t "apply: ~S ~S~%" (apply #'+ '(1 2 3)) (apply #'+ 1 2 '(3 4)))
(format t "funcall-symbol: ~S~%" (funcall '+ 1 2))
