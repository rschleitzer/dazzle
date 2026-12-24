<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define ampersand "&#38;")
(define less-than "&#60;")

(element cookbook
  (make element gi: "p"
    (literal "Salt " ampersand " pepper, " less-than " 5 g. ")
    (make formatting-instruction
      data: (string-append "Salt " ampersand " pepper, "
                           less-than " 5 g."))))
