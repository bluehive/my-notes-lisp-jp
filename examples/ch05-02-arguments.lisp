;;;; ch05-02-arguments.lisp
;;;; 第5章 5.2節: 関数の引数
(defun greet (name &optional (greeting "Hello"))
  (format nil "~A, ~A!" greeting name))
(format t "greet: ~S ~S~%" (greet "Lisp") (greet "Lisp" "Hi"))

(defun greet2 (name &optional (greeting "Hello" greeting-p))
  (if greeting-p
      (format nil "~A, ~A!" greeting name)
      (format nil "Hello, ~A! (default)" name)))
(format t "greet2: ~S ~S~%" (greet2 "Lisp") (greet2 "Lisp" "Hello"))

(defun my-list (&rest items)
  items)
(format t "rest: ~S~%" (my-list 1 2 3))

(defun make-range (&key (start 0) (end 10) (step 1))
  (loop for i from start below end by step collect i))
(format t "key: ~S ~S~%" (make-range) (make-range :start 2 :end 5))
