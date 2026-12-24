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
    (begin 1 2)
    (let ((count 1)) (begin (set! count (+ count 1)) count))
    (vector 1 2 3)
    (vector-ref (vector 1 2 3) 1)
    (make-vector 2 0)
    (vector->list (list->vector (list 1 2)))
    (eqv? "a" "a")
    (memv 2 (list 1 2 3))
    (call-with-current-continuation (lambda (return) (+ 1 (return 7))))
    (quantity->string 2pt)
    (if #f 1)))
