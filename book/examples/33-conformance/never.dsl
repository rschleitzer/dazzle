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
    (cond (1 => (lambda (x) (+ x 1))) (else 0))
    (let ((x 1)) (define y 2) (+ x y))
    (caaddr (list 1 2 (list 3)))
    (vector-length (vector 1 2))
    (for-each (lambda (x) x) (list 1 2))
    (delay 1)))
