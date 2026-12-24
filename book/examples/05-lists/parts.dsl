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
    (car '(1 2 3))
    (cdr '(1 2 3))
    (car (cdr '(1 2 3)))
    (cdr '(3))
    (null? '())
    (null? '(3))
    (cons 1 '(2 3))
    (cons 3 '())
    (cons 1 (cons 2 (cons 3 '())))
    (cons '(1 2) '(3 4))
    (cons 1 2)))
