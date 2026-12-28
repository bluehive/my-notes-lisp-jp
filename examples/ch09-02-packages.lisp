;;;; ch09-02-packages.lisp
;;;; 第9章 9.2節: パッケージ
(defpackage :my-app
  (:use :cl)
  (:nicknames :app)
  (:export :hello))
(in-package :my-app)
(defun hello ()
  "hello, world")
(in-package :cl-user)
(format t "hello: ~S~%" (my-app:hello))
(format t "find-package: ~S~%" (not (null (find-package :my-app))))
(format t "symbol-package: ~S~%"
        (package-name (symbol-package 'my-app:hello)))
