<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(element memo
  (sosofo-append
    (make formatting-instruction
      data: (string-append
              "&#60;?xml version=\"1.0\" encoding=\"UTF-8\"?>" newline))
    (make element gi: "note"
      (process-matching-children "subject"))
    (make formatting-instruction data: newline)))
