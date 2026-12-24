<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The workbench: (try ...) reports the value of each of its arguments.
(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))
(define (try #!rest values)
  (let loop ((rest values))
    (if (null? rest)
        (empty-sosofo)
        (let ((shown (debug (car rest))))
          (loop (cdr rest))))))

(define (hypotenuse a b)
  (let ((a2 (* a a))
        (b2 (* b b)))
    (sqrt (+ a2 b2))))

(define (label number title)
  (let* ((n (number->string number))
         (prefix (string-append n ". ")))
    (string-append prefix title)))

(root
  (try
    (let ((x 2) (y 3)) (* x y))
    (let ((width 100) (margin 15))
      (- width (* 2 margin)))
    (hypotenuse 3 4)
    (let* ((x 2) (y (* x 10))) (+ x y))
    (label 3 "Names and Procedures")
    (let ((x 1))
      (let ((x 2) (y x))
        (+ (* 10 x) y)))))
