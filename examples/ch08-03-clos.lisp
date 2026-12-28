;;;; ch08-03-clos.lisp
;;;; 第8章 8.3節: CLOS
(defclass person ()
  ((name :initarg :name
         :accessor name)
   (age  :initarg :age
         :initform 0
         :accessor age)))
(defparameter *p* (make-instance 'person :name "Alice" :age 30))
(format t "person: ~S ~S~%" (name *p*) (age *p*))

(defclass employee (person)
  ((id :initarg :id :accessor id)))
(defparameter *e* (make-instance 'employee :name "Bob" :age 25 :id 1))
(format t "employee: ~S ~S~%" (name *e*) (id *e*))

(defgeneric describe-it (obj))
(defmethod describe-it ((obj person))
  (format nil "~A (~A years old)" (name obj) (age obj)))
(defmethod describe-it ((obj employee))
  (format nil "~A, id ~A" (call-next-method) (id obj)))
(format t "describe: ~S~%" (describe-it *p*))
(format t "describe-employee: ~S~%" (describe-it *e*))
