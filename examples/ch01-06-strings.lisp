;;;; ch01-06-strings.lisp
;;;; 第1章 6節: 文字列操作

(format t "length: ~S~%" (length "abc"))
(format t "char: ~S~%" (char "abc" 0))
(format t "subseq: ~S~%" (subseq "abcdef" 1 4))
(format t "concat: ~S~%" (concatenate 'string "foo" "bar"))
(format t "string=: ~S~%" (string= "abc" "abc"))
(format t "string= case: ~S~%" (string= "abc" "ABC"))
(format t "string-equal: ~S~%" (string-equal "abc" "ABC"))
(format t "upcase: ~S~%" (string-upcase "abc"))
(format t "search: ~S~%" (search "cd" "abcdef"))
