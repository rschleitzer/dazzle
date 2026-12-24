<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(define (probe name string)
  (sosofo-append
    (make element gi: name
      attributes: (list (list "value" string))
      (literal string))
    (make formatting-instruction data: newline)))

(element memo
  (sosofo-append
    (probe "plain"       "tea and cake")
    (probe "ampersand"   "tea &#38; cake")
    (probe "angles"      "1 &#60; 2 > 0")
    (probe "double"      "say \"yes\"")
    (probe "single"      "it's")
    (probe "both"        "it's \"yes\"")
    (probe "everything"  "&#60;a href=\"x\">it's R&#38;D&#60;/a>")
    (make formatting-instruction
      data: "&#60;!-- written as it is: &#60; &#38; > -->")))
