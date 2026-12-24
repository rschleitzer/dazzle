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

(define (size n)
  (cond ((< n 10)  "small")
        ((< n 100) "medium")
        (else      "large")))

(define (sign n)
  (cond ((< n 0) -1)
        ((= n 0) 0)
        (else 1)))

(define (heading-size level)
  (case level
    ((1)   24)
    ((2)   18)
    ((3 4) 14)
    (else  12)))

(define (unit-name abbreviation)
  (case abbreviation
    (("g")  "gram")
    (("kg") "kilogram")
    (("ml") "millilitre")
    (else   abbreviation)))

(root
  (try
    (size 7)
    (size 70)
    (size 700)
    (sign -5)
    (heading-size 1)
    (heading-size 4)
    (heading-size 9)
    (unit-name "kg")
    (unit-name "cup")))
