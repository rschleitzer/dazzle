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

(element cookbook    (process-children))
(element recipe      (process-children))
(element ingredients (process-children))

(element item
  (line "something without an amount: " (text)))

(element (item (unit "g"))
  (line "weighed: " (text)))

(element (item (unit "kg"))
  (line "weighed: " (text)))

(element (item (unit "ml"))
  (line "measured: " (text)))

(element (recipe (course "dessert") ingredients item)
  (sosofo-append
    (line "For the dessert:")
    (next-match)))
