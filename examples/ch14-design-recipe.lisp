;;;; 第14章 小さなコードの設計レシピ の例。
;;;; 実行: sbcl --script examples/ch14-design-recipe.lisp
;;;; 依存なし（FiveAM は使わない）。SBCL のパッケージロックを避けるため、
;;;; 2倍する関数は double ではなく double-number と名付けます。

(defun double-number (n)
  (* 2 n))

(defun traffic-light-next (light)
  (case light
    (:red :green)
    (:green :yellow)
    (:yellow :red)
    (otherwise
      (error "Invalid traffic light: ~A" light))))

(defun percentage-p (n)
  (and (realp n)
       (<= 0 n 100)))

(deftype percentage ()
  '(real 0 100))

(defun has-valid-id-p (x)
  (cond
    ((null x) nil)
    ((integerp x) t)
    (t (error "Invalid ID: ~A" x))))

(defstruct person name age)

(defun birthday (person)
  (make-person
   :name (person-name person)
   :age (1+ (person-age person))))

(defun sum-list (lst)
  (cond
    ((null lst) 0)
    (t (+ (car lst) (sum-list (cdr lst))))))

(defun double-all (numbers)
  (mapcar #'double-number numbers))

(declaim (ftype (function (integer) boolean) even-number-p odd-number-p))
(defun even-number-p (n)
  (cond ((zerop n) t)
        (t (odd-number-p (1- n)))))

(defun odd-number-p (n)
  (cond ((zerop n) nil)
        (t (even-number-p (1- n)))))

(defun my-gcd (a b)
  (if (zerop b)
      a
      (my-gcd b (mod a b))))

;;; テスト（assert は失敗時にエラーを送出し、スクリプトが異常終了します）
(assert (= (double-number 2) 4))
(assert (= (double-number 3.5) 7.0))
(assert (= (double-number 0) 0))
(assert (eq (traffic-light-next :red) :green))
(assert (eq (traffic-light-next :green) :yellow))
(assert (eq (traffic-light-next :yellow) :red))
(assert (percentage-p 0))
(assert (percentage-p 100))
(assert (not (percentage-p -1)))
(assert (not (percentage-p 101)))
(assert (not (has-valid-id-p nil)))
(assert (has-valid-id-p 123))
(let ((p (make-person :name "Bob" :age 30)))
  (assert (= (person-age (birthday p)) 31))
  (assert (string= (person-name (birthday p)) "Bob")))
(assert (= (sum-list nil) 0))
(assert (= (sum-list '(1 2 3 4)) 10))
(assert (equal (double-all '(1 2 3)) '(2 4 6)))
(assert (even-number-p 4))
(assert (odd-number-p 5))
(assert (even-number-p 0))
(assert (not (odd-number-p 0)))
(assert (= (my-gcd 12 18) 6))

(format t "~A~%" (double-number 3.5))
(format t "~S~%" (traffic-light-next :red))
(format t "~A ~A~%" (percentage-p 100) (percentage-p -1))
(format t "~A ~A~%" (typep 50 'percentage) (typep 101 'percentage))
(format t "~A ~A~%" (has-valid-id-p nil) (has-valid-id-p 123))
(format t "~A~%" (person-age (birthday (make-person :name "Bob" :age 30))))
(format t "~A~%" (sum-list '(1 2 3 4)))
(format t "~S~%" (double-all '(1 2 3)))
(format t "~A ~A~%" (even-number-p 4) (odd-number-p 5))
(format t "~A~%" (my-gcd 12 18))
(format t "~A~%"
        (handler-case (traffic-light-next :blue)
            (error (e) (princ-to-string e))))
