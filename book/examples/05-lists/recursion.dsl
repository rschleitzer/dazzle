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

(define (sum numbers)
  (if (null? numbers)
      0
      (+ (car numbers) (sum (cdr numbers)))))

(define (count items)
  (if (null? items)
      0
      (+ 1 (count (cdr items)))))

(define (squares numbers)
  (if (null? numbers)
      '()
      (cons (* (car numbers) (car numbers))
            (squares (cdr numbers)))))

(define (join strings separator)
  (cond ((null? strings) "")
        ((null? (cdr strings)) (car strings))
        (else (string-append (car strings)
                             separator
                             (join (cdr strings) separator)))))

(define (count-up from to)
  (if (> from to)
      '()
      (cons from (count-up (+ from 1) to))))

(root
  (try
    (sum '(1 2 3))
    (sum '())
    (count '("a" "b" "c" "d"))
    (squares '(1 2 3 4))
    (join '("flour" "water" "salt") ", ")
    (join '("flour") ", ")
    (join '() ", ")
    (count-up 1 10)
    (sum (count-up 1 100))
    (sum (count-up 1 100000))))
