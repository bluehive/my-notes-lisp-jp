;;;; 第13章 メタプログラミングと計算の抽象化 の例。
;;;; 実行: sbcl --script examples/ch13-metaprogramming.lisp
;;;; 出力は SBCL を前提とします。マクロ展開の表示はプリティプリントを切って安定させます。

(defmacro my-if (condition then else)
  `(if ,condition ,then ,else))

(defmacro swap! (a b)
  (let ((tmp (gensym)))
    `(let ((,tmp nil))
       (setf ,tmp ,a)
       (setf ,a ,b)
       (setf ,b ,tmp))))

(defun twice (f)
  (lambda (x) (funcall f (funcall f x))))

(let ((*print-pretty* nil))
  (format t "~S~%"
          (macroexpand-1 '(my-if (> x 0)
                          (format t "positive~%")
                          (format t "non-positive~%")))))

(let ((x 5))
  (my-if (> x 0)
         (format t "positive~%")
         (format t "non-positive~%")))

(let ((x 1) (y 2))
  (swap! x y)
  (format t "~A ~A~%" x y))

(format t "~A~%" (funcall (twice (lambda (n) (* n n))) 2))
