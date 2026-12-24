<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(element field
  (line (attribute-string "name" (parent)) "."
        (attribute-string "name") ": "
        (attribute-string "type")
        (if (equal? (attribute-string "required") "yes")
            ", required"
            "")))

(element doc (empty-sosofo))
