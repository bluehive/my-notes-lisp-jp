;;;; ch09-01-file-io.lisp
;;;; 第9章 9.1節: ファイル入出力
;;; 実行したディレクトリに一時ファイルを作り、最後に削除する
(with-open-file (out "sample.txt"
                     :direction :output
                     :if-exists :supersede
                     :external-format :utf-8)
  (write-line "hello" out)
  (format out "number: ~D~%" 42))
(with-open-file (in "sample.txt" :direction :input :external-format :utf-8)
  (loop for line = (read-line in nil nil)
        while line
        do (format t "line: ~A~%" line)))
(format t "probe: ~S~%" (not (null (probe-file "sample.txt"))))
(delete-file "sample.txt")

(with-open-file (out "data.sexp"
                     :direction :output
                     :if-exists :supersede)
  (with-standard-io-syntax
    (print '(1 2 3) out)))
(format t "read: ~S~%"
        (with-open-file (in "data.sexp")
          (with-standard-io-syntax
            (read in))))
(delete-file "data.sexp")
