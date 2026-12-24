;;;; ch01-03-setf.lisp
;;;; 第1章 3節: 代入と SETF

;;; 変数への代入
(let ((x 1))
  (format t "before: ~S~%" x)
  (format t "setf-return: ~S~%" (setf x 10))
  (format t "after: ~S~%" x))

;;; 配列の要素への代入
(let ((vec (vector 1 2 3)))
  (setf (aref vec 1) 20)
  (format t "vector: ~S~%" vec))

;;; プロパティリストの値への代入
(let ((plist (list :a 1 :b 2)))
  (setf (getf plist :b) 99)
  (format t "plist: ~S~%" plist))
