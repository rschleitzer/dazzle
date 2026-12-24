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
    (* 60 60 24)
    (/ (+ 17 21 22) 3)
    (remainder 1000 7)
    (string-append "dazzle" " " "book")
    (string-length (string-append "dazzle" " " "book"))
    (substring "stylesheet" 5 10)
    (and (>= 15 10) (<= 15 20))
    (string-append (number->string (* 7 6)) " pages")))
