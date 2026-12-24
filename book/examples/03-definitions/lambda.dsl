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

(define (square x) (* x x))

(define cube
  (lambda (x) (* x x x)))

(define (twice f x)
  (f (f x)))

(root
  (try
    (cube 3)
    ((lambda (x) (* x x x)) 3)
    (twice square 3)
    (twice cube 2)
    (twice (lambda (s) (string-append s "!")) "go")
    (procedure? square)
    (procedure? +)
    (procedure? 3)))
