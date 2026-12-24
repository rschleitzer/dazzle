<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; Every rule says in a line of text that it was taken.

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (text)
  (data (current-node)))

(default (empty-sosofo))

(element cookbook (process-children))
(element recipe   (process-children))
(element steps    (process-children))

(define (place)
  (string-append (id (ancestor "recipe")) " "
                 (number->string (child-number))))

(element step
  (line "a step in the middle: " (place)))

(element (step position: first-of-type)
  (line "a first step: " (place)))

(element (step position: last-of-type)
  (line "a last step: " (place)))

(element note
  (line "one of several notes: " (place)))

(element (note only: of-type)
  (line "an only note: " (place)))

(element (#t title)
  (line "a title in whatever: " (text)))
