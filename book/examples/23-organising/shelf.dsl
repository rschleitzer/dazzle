<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))

(define who "shelf")
(define a "a from shelf")
(define b "b from shelf")
(define c "c from shelf")

(define (asks-who)
  (string-append "shelf.dsl sees " who))
