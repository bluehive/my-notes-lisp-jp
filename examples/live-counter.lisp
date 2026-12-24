;;;; live-counter.lisp
;;;; 第12章: ライブカウンター

(defvar *counter* 0)

(defun reset-counter ()
  (setf *counter* 0))

(defun add-counter (n)
  (incf *counter* n))

(defun counter-value ()
  *counter*)

(format t "initial: ~S~%" (counter-value))

(add-counter 3)
(format t "after add 3: ~S~%" (counter-value))

;;; 関数を再定義する: 1 回の呼び出しで 2 倍加算する
(defun add-counter (n)
  (incf *counter* (* 2 n)))

(add-counter 4)
(format t "after redefined add 4: ~S~%" (counter-value))

(reset-counter)
(format t "after reset: ~S~%" (counter-value))

;;; defvar は既存の束縛を上書きしない
(defvar *counter* 100)
(format t "after defvar 100: ~S~%" (counter-value))

;;; defparameter は常に代入する
(defparameter *counter* 100)
(format t "after defparameter 100: ~S~%" (counter-value))
