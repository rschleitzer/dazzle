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

(define (square x) (* x x))

(define (shout s) (string-append s "!"))

(root
  (try
    (map square '(1 2 3 4))
    (map shout '("stir" "bake" "eat"))
    (map string-length '("flour" "water" "salt"))
    (map (lambda (n) (* n 1.5)) '(2 4 6))
    (map + '(1 2 3) '(10 20 30))
    (apply + '(1 2 3))
    (apply max '(3 9 4))
    (apply string-append '("a" "b" "c"))
    (apply string-append (map shout '("stir" "bake")))))
