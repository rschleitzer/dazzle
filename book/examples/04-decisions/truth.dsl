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
    (if #f "true" "false")
    (if #t "true" "false")
    (if 0 "true" "false")
    (if "" "true" "false")
    (if "no" "true" "false")
    (if (string->number "12") "a number" "not a number")
    (if (string->number "twelve") "a number" "not a number")))
