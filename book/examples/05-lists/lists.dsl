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
    (list 1 2 3)
    (list "flour" "water" "salt")
    (list 1 "two" #t)
    (list)
    (list (list 1 2) (list 3 4))
    (length (list 1 2 3))
    (list-ref (list "a" "b" "c") 1)
    (append (list 1 2) (list 3) (list 4 5))
    (reverse (list 1 2 3))
    (member 2 (list 1 2 3))
    (member 9 (list 1 2 3))))
