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

(element cookbook
  (sosofo-append
    (line "In the mode short:")
    (with-mode short (process-children))
    (line "In no mode:")
    (process-children)))

(default (empty-sosofo))

(element recipe (process-matching-children "title" "note"))

(element title
  (line "  a title: " (text)))

(element (recipe title)
  (line "  the title of a recipe: " (text)))

(element note
  (line "  a note"))

(mode short
  (element title
    (line "  short, a title: " (text)))

  (default
    (line "  short, something else: " (gi))))
