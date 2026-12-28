;;;; ch07-03-keyword-arguments.lisp
;;;; 第7章 7.3節: キーワード引数
(defun greet (name &key (greeting "Hello") punctuation)
  (format nil "~A, ~A~A" greeting name (or punctuation "!")))
(format t "greet: ~S ~S~%" (greet "Lisp") (greet "Lisp" :greeting "Hi"))
(format t "remove-count: ~S~%" (remove 2 '(1 2 3 2) :count 1))
(format t "find-if: ~S~%" (find-if #'evenp '(1 3 4 6)))
(format t "sort-strings: ~S~%" (sort (list "b" "a" "c") #'string<))
