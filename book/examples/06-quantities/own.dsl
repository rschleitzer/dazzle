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

(define-unit px (/ 1in 96))

(define %page-width%  210mm)
(define %margin%      25mm)
(define %text-width%  (- %page-width% (* 2 %margin%)))

(define (in-mm length)
  (string-append (number->string (/ length 1mm)) " mm"))

(root
  (try
    96px
    10px
    %text-width%
    (/ %text-width% 1mm)
    (in-mm %text-width%)
    (in-mm 1in)
    (quantity? 12pt)
    (number? 12pt)
    (quantity? 12)
    (number? 12)))
