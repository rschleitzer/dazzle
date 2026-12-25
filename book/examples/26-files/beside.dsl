<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class empty-element
  "UNREGISTERED::James Clark//Flow Object Class::empty-element")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class directory
  "UNREGISTERED::Dazzle//Flow Object Class::directory")
(declare-flow-object-class file-copy
  "UNREGISTERED::Dazzle//Flow Object Class::file-copy")

(define picture "fig/records.svg")

(element schema
  (make directory
    path: "site"
    (make file-copy
      source: picture
      system-id: picture)
    (make entity
      system-id: "index.html"
      (make element
        gi: "html"
        (make element
          gi: "body"
          (make element
            gi: "h1"
            (literal "The records of " (attribute-string "name")))
          (make empty-element
            gi: "img"
            attributes: (list (list "src" picture)
                              (list "alt" "The records and what they refer to")))
          (make element
            gi: "ul"
            (process-matching-children "record")))))))

(element record
  (make element
    gi: "li"
    (literal (attribute-string "name"))))
