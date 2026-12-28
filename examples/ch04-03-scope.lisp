;;;; ch04-03-scope.lisp
;;;; 第4章 4.3節: スコープと束縛
;;; クロージャ: 関数を値として返す形
(let ((count 0))
  (defun next-count ()
    (incf count)))
(format t "counter: ~S ~S~%" (next-count) (next-count))

(defvar *depth* 0)
(defun show-depth ()
  *depth*)
(format t "dynamic: ~S ~S~%" (let ((*depth* 5)) (show-depth)) (show-depth))
(format t "setf: ~S~%" (let ((x 1)) (setf x 2) x))
