;;;; ch07-02-sequences.lisp
;;;; 第7章 7.2節: シーケンス操作
(format t "subseq: ~S ~S~%" (subseq "abcdef" 1 4) (subseq "abcdef" 2))
(format t "position: ~S ~S~%"
        (position 2 '(1 2 3))
        (position "b" '("a" "b" "c") :test #'equal))
(format t "count: ~S ~S~%" (count #\a "banana") (count #\a "banana" :start 2))
(format t "remove: ~S~%" (remove 2 '(1 2 3 2)))
(format t "concatenate: ~S ~S~%"
        (concatenate 'string "foo" "bar")
        (concatenate 'list '(1 2) '(3 4)))
(format t "map: ~S~%" (map 'list #'1+ '(1 2 3)))
(format t "reduce: ~S~%" (reduce #'+ #(1 2 3 4)))
(format t "find: ~S~%" (find 4 '(1 2 3 4) :test #'=))
