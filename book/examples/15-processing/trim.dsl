<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (bracketed content)
  (sosofo-append
    (make formatting-instruction data: "[")
    content
    (make formatting-instruction data: "]")))

(element memo
  (sosofo-append
    (bracketed (process-children))
    (bracketed (process-children-trim))))
