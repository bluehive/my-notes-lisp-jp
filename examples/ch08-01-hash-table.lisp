;;;; ch08-01-hash-table.lisp
;;;; 第8章 8.1節: ハッシュテーブル
(defparameter *table* (make-hash-table :test #'equal))
(setf (gethash "apple" *table*) 3)
(format t "gethash: ~S~%" (multiple-value-list (gethash "apple" *table*)))
(format t "missing: ~S~%" (multiple-value-list (gethash "banana" *table*)))
(setf (gethash "empty" *table*) nil)
(format t "empty: ~S~%" (multiple-value-list (gethash "empty" *table*)))
(format t "count: ~S~%" (hash-table-count *table*))
(format t "remhash: ~S~%" (remhash "apple" *table*))
(clrhash *table*)
(format t "after-clrhash: ~S~%" (hash-table-count *table*))
