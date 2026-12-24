<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (name-of node)
  (attribute-string "name" node))

(element record
  (sosofo-append
    (line "record " (name-of (current-node)))
    (process-matching-children "field")))

(element field
  (if (and (equal? (attribute-string "type") "ref")
           (not (attribute-string "of")))
      (error (string-append "the field " (name-of (current-node))
                            " refers to nothing"))
      (line "  field " (name-of (current-node)))))

(element enum (empty-sosofo))
