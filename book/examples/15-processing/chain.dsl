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

(element title
  (line "a title: " (text)))

(element (recipe title)
  (line "the title of a recipe: " (text)))

(element intro    (process-matching-children "em"))
(element steps    (process-children))
(element step     (process-matching-children "em"))

(element em
  (line "an emphasis: " (text)))

(element (step em)
  (line "an emphasis in a step: " (text)))

(element (steps step em)
  (line "an emphasis in a step among steps: " (text)))
