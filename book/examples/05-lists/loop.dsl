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

(define (sum-to n)
  (let loop ((i 1) (total 0))
    (if (> i n)
        total
        (loop (+ i 1) (+ total i)))))

(define (backwards items)
  (let loop ((rest items) (done '()))
    (if (null? rest)
        done
        (loop (cdr rest) (cons (car rest) done)))))

(root
  (try
    (sum-to 10)
    (sum-to 100)
    (backwards '(1 2 3))))
