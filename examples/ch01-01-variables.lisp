;;;; ch01-01-variables.lisp
;;;; 第1章 1節: グローバル変数と定数

;;; 宣言だけして値を持たない変数
(defvar *count*)

;;; まだ束縛がないので 15 が代入される
(defvar *count* 15)
(format t "defvar first: ~S~%" *count*)

;;; すでに束縛があるので、defvar は何もしない
(defvar *count* 99)
(format t "defvar second: ~S~%" *count*)

;;; defparameter は毎回代入する
(defparameter *count* 20)
(format t "defparameter: ~S~%" *count*)

;;; 定数
(defconstant +limit+ 100)
(format t "defconstant: ~S~%" +limit+)
