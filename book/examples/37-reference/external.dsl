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

;; A procedure of the standard, by its public identifier.
(define original-list
  (external-procedure "ISO/IEC 10179:1996//Procedure::list"))

;; The stylesheet gives the name another meaning.
(define (list #!rest items)
  "not a list any more")

;; Nothing has this public identifier.
(define missing
  (external-procedure "UNREGISTERED::Nobody//Procedure::nothing"))

(element memo
  (try
    (list 1 2 3)
    (original-list 1 2 3)
    missing
    (procedure? original-list)))
