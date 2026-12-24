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

(define (absolute n)
  (if (< n 0) (- n) n))

(define (largest a b c)
  (cond ((and (>= a b) (>= a c)) a)
        ((>= b c) b)
        (else c)))

(define (leap-year? year)
  (or (= (remainder year 400) 0)
      (and (= (remainder year 4) 0)
           (not (= (remainder year 100) 0)))))

(define (course-name course)
  (case course
    (("starter") "To begin with")
    (("main")    "Main courses")
    (("dessert") "To finish")
    (else        "Other things")))

(define (number-or-zero s)
  (or (string->number s) 0))

(root
  (try
    (absolute -12)
    (absolute 12)
    (largest 3 9 4)
    (largest 9 9 1)
    (leap-year? 1900)
    (leap-year? 2000)
    (leap-year? 2024)
    (course-name "dessert")
    (course-name "snack")
    (number-or-zero "250")
    (number-or-zero "a pinch")))
