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
    #t
    #f
    (< 1 2)
    (> 1 2)
    (<= 3 3)
    (= 3 3.0)
    (< 1 2 3)
    (< 1 3 2)
    (string=? "apple" "apple")
    (string=? "apple" "Apple")
    (equal? "apple" "apple")
    (equal? 3 3)
    (not #t)
    (not (< 1 2))
    (and (< 1 2) (< 2 3))
    (and (< 1 2) (> 2 3))
    (or (> 1 2) (< 2 3))
    (number? 42)
    (number? "42")
    (string? "42")
    (even? 10)
    (zero? 0)))
