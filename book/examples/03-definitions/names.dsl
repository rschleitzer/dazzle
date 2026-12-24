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

(define text-width (- page-width (* 2 margin)))
(define page-width 210)
(define margin 25)
(define title "The dazzle Book")

(root
  (try
    page-width
    margin
    text-width
    title
    (string-length title)
    (string-append title ", second edition")))
