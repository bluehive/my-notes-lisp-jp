;;;; live-data-exploration.lisp
;;;; 第12章: データの対話的な探索

(defvar *books*
  (list (list :title "Lisp入門" :price 2000)
        (list :title "SICP" :price 3500)
        (list :title "On Lisp" :price 2800)))

(defun total-price (books)
  (reduce #'+ books :key (lambda (b) (getf b :price))))

(defun book-titles (books)
  (mapcar (lambda (b) (getf b :title)) books))

(format t "titles: ~S~%" (book-titles *books*))
(format t "total: ~S~%" (total-price *books*))

;;; 要素の値を変更する
(setf (getf (first *books*) :price) 2200)
(format t "total after update: ~S~%" (total-price *books*))

;;; リストに追加する
(push (list :title "Common Lisp 入門" :price 1500) *books*)
(format t "count: ~S~%" (length *books*))
(format t "total after push: ~S~%" (total-price *books*))

;;; ハッシュテーブルを調べる
(defvar *inventory* (make-hash-table :test #'equal))

(setf (gethash "Lisp入門" *inventory*) 2)
(setf (gethash "SICP" *inventory*) 1)

(format t "inventory SICP: ~S~%" (gethash "SICP" *inventory*))

(incf (gethash "SICP" *inventory*))
(format t "inventory SICP after incf: ~S~%" (gethash "SICP" *inventory*))
(format t "inventory missing: ~S~%" (gethash "存在しない本" *inventory*))
