<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")

(declare-flow-object-class side-note
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::side-note")

(declare-characteristic heading-level
  "UNREGISTERED::James Clark//Characteristic::heading-level" 0)

(define counts (vector 0 0 0))

(element memo
  (make simple-page-sequence
    (process-children)))

(element subject
  (make paragraph
    heading-level: 1
    (process-children)
    (make page-footnote
      placement: 'bottom
      (literal "A memo."))))

(element p
  (make paragraph
    (process-children)
    (make side-note
      (literal "Read me."))))
