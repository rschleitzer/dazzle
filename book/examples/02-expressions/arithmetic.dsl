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
    (+ 1 2)
    (- 10 3)
    (* 4 5)
    (/ 20 4)
    (+ 1 2 3 4)
    (* 2 3 4)
    (- 5)
    (* 2 (+ 3 4))
    (+ (* 2 3) (* 4 5))
    (/ (+ 10 20 30) 3)))
