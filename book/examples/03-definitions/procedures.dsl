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

(define (square x)
  (* x x))

(define (average a b)
  (/ (+ a b) 2))

(define (page-label n)
  (string-append "Page " (number->string n)))

(define (between? x low high)
  (and (>= x low) (<= x high)))

(define (sum-of-squares a b)
  (+ (square a) (square b)))

(root
  (try
    (square 7)
    (square (square 2))
    (average 3 8)
    (page-label 12)
    (between? 15 10 20)
    (sum-of-squares 3 4)))
