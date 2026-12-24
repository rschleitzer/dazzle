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
    '(1 2 3)
    '("flour" "water" "salt")
    '()
    (list 1 (+ 1 1) 3)
    '(1 (+ 1 1) 3)
    (length '(1 (+ 1 1) 3))
    (equal? '(1 2 3) (list 1 2 3))))
