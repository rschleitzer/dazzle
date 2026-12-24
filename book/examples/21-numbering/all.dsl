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

(define all-element-number
  (external-procedure
    "UNREGISTERED::James Clark//Procedure::all-element-number"))

(define (patch)
  (element-with-id "patch"))

(root
  (try
    (all-element-number (patch))
    (all-element-number (element-with-id "before"))
    (all-element-number (parent (element-with-id "before")))
    (all-element-number (select-elements (children (patch)) "title"))
    (all-element-number)))
