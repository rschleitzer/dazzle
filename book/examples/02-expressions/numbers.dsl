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

(root
  (try
    42
    -7
    3.25
    .5
    1e3
    (/ 7 2)
    (/ 6 3)
    (/ 1 3)
    (* 4 2.5)
    (+ 0.1 0.2)
    (quotient 7 2)
    (remainder 7 2)
    (max 3 8 5)
    (min 3 8 5)
    (abs -4)
    (round 2.4)
    (floor 2.7)
    (ceiling 2.2)
    (expt 2 10)))
