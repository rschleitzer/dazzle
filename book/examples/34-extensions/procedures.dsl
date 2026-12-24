<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))

(define read-entity
  (external-procedure "UNREGISTERED::James Clark//Procedure::read-entity"))

(define all-element-number
  (external-procedure
    "UNREGISTERED::James Clark//Procedure::all-element-number"))

(define language
  (external-procedure "UNREGISTERED::OpenJade//Procedure::language"))

;; A procedure of the standard, asked for by its public identifier.
(define pair
  (external-procedure "ISO/IEC 10179:1996//Procedure::cons"))

;; A public identifier the engine does not know.
(define missing
  (external-procedure "UNREGISTERED::Nobody//Procedure::missing"))

(define (show #!rest values)
  (empty-sosofo))

(element leaflet
  (show (debug (read-entity "greeting.txt"))
        (debug (all-element-number (current-node)))
        (debug (map all-element-number
                    (node-list->list (children (current-node)))))
        (debug (pair 1 2))
        (debug missing)
        (debug (language 'en 'us))))
