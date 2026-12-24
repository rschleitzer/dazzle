<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY % draft "IGNORE">
  <!ENTITY % final "INCLUDE">
]>

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))

<![%draft;[
(element note
  (say "a note, in draft"))
]]>

<![%final;[
(element note
  (say "a note, final"))
]]>
