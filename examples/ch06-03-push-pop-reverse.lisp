;;;; ch06-03-push-pop-reverse.lisp
;;;; 第6章 6.3節: PUSH、POP、REVERSE
(let ((stack (list)))
  (push 1 stack)
  (push 2 stack)
  (format t "pop: ~S stack: ~S~%" (pop stack) stack))
(format t "reverse: ~S~%" (reverse '(1 2 3)))
(let ((x (list 1 2 3)))
  (setf x (nreverse x))
  (format t "nreverse: ~S~%" x))
