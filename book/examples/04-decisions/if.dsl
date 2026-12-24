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

(define (page-side n)
  (if (even? n) "left" "right"))

(define (plural n word)
  (if (= n 1)
      (string-append "1 " word)
      (string-append (number->string n) " " word "s")))

(root
  (try
    (if (< 1 2) "yes" "no")
    (if (> 1 2) "yes" "no")
    (page-side 7)
    (page-side 8)
    (plural 1 "page")
    (plural 12 "page")
    (+ 100 (if (even? 7) 10 20))))
