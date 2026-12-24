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
  (sosofo-append
    (line "recipe " (id))
    (process-matching-children "title")))

(element (recipe (course "dessert"))
  (sosofo-append
    (line "A dessert comes last:")
    (next-match)))

(id soup
  (sosofo-append
    (line "The soup is special:")
    (next-match)))

(element title
  (line "  [" (text) "]"))

(element (recipe title)
  (sosofo-append
    (line "  its title:")
    (next-match)))
