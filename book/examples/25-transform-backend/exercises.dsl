<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class empty-element
  "UNREGISTERED::James Clark//Flow Object Class::empty-element")
(declare-flow-object-class document-type
  "UNREGISTERED::James Clark//Flow Object Class::document-type")
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(define (break)
  (make formatting-instruction data: newline))

(element memo
  (sosofo-append
    (make document-type
      name: "html"
      public-id: "-//W3C//DTD HTML 4.01//EN")
    (make element gi: "html"
      (break)
      (make element gi: "body"
        attributes: (list (list "class" (attribute-string "status")))
        (break)
        (process-children))
      (break))
    (break)))

(element subject
  (sosofo-append
    (make element gi: "h1" (process-children))
    (break)))

(element p
  (sosofo-append
    (make element gi: "p"
      attributes: (if (id)
                      (list (list "id" (id)))
                      '())
      (process-children))
    (break)))

(element b
  (make element gi: "strong" (process-children)))

(element br
  (make empty-element gi: "br"))
