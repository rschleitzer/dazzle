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

(define (double x) (* 2 x))

(define (fahrenheit celsius)
  (+ 32 (* 1.8 celsius)))

(define (initial s)
  (substring s 0 1))

(define (framed s #!optional (mark "*"))
  (string-append mark " " s " " mark))

(define (text-width page-width margin)
  (let ((both (* 2 margin)))
    (- page-width both)))

(root
  (try
    (double 21)
    (fahrenheit 100)
    (fahrenheit 37)
    (initial "dazzle")
    (framed "Note")
    (framed "Note" "#")
    (text-width 210 25)))
