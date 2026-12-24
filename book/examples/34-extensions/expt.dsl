<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))

;; The addition of the same name, under a name of its own here.
(define other-expt
  (external-procedure "UNREGISTERED::OpenJade//Procedure::expt"))

(define (show #!rest values)
  (empty-sosofo))

(element leaflet
  (show (debug (expt 2 10))
        (debug (expt 3 2))
        (debug (other-expt 2pt 3))
        (debug (other-expt 3 2))
        (debug (other-expt 2 10))))
