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

(element recipe
  (line "by its name: " (id)))

(element (recipe (course "dessert"))
  (line "by an attribute: " (id)))

(element (cookbook recipe)
  (line "by its parent: " (id)))

(id bread
  (line "by its ID: " (id)))
