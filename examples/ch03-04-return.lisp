;;;; ch03-04-return.lisp
;;;; 第3章 3.4節: 繰り返しの値を返す
(format t "loop-return: ~S~%"
        (loop for x in '(1 3 4 5)
              when (evenp x)
                return x))
