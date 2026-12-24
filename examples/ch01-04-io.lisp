;;;; ch01-04-io.lisp
;;;; 第1章 4節: 入出力

(format t "hello, ~A!~%" "world")
(format t "~S~%" "quoted")
(format t "~D items~%" 3)

(let ((name "Lisp"))
  (format t "~A has ~D letters~%" name (length name)))

(format t "~{~A~^, ~}~%" '("a" "b" "c"))
(format t "to-string: ~S~%" (format nil "~A-~A" "x" "y"))
