;; raw.dsl: no declaration and no tags, expressions alone.

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))

(element note
  (say "<b>bold</b>, AT&T, <?x>: nothing is markup here"))
