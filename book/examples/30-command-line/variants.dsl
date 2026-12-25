<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY % formal "IGNORE">
<![%formal;[
<!ENTITY greeting "Dear ">
]]>
<!ENTITY greeting "To ">
]>

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(element letter
  (sosofo-append
    (line "&greeting;" (data (select-elements (children (current-node)) "to")))
    (process-matching-children "p")))

(element p
  (line (data (current-node))))
