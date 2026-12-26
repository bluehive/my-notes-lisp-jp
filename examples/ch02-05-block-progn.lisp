;;;; ch02-05-block-progn.lisp
;;;; 第2章 2.5節: BLOCK と PROGN

(format t "progn: ~S~%" (progn 1 2 3))
(format t "block: ~S~%"
        (block :found
          (dolist (x '(1 2 3))
            (when (evenp x)
              (return-from :found x)))
          :not-found))
