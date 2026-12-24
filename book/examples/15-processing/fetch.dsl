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

(element cookbook
  (sosofo-append
    (line "The pears:")
    (process-element-with-id "pears")
    (line "The first step of the book:")
    (process-first-descendant "step")
    (line "The first introduction or note:")
    (process-first-descendant "note" "intro")))

(element recipe
  (line "  recipe " (id)))

(element step
  (line "  step " (number->string (child-number))
        " of " (id (ancestor "recipe"))))

(element intro
  (line "  the introduction of " (id (ancestor "recipe"))))

(element note
  (line "  a note of " (id (ancestor "recipe"))))
