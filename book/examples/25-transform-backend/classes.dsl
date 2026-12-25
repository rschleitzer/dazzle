<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class empty-element
  "UNREGISTERED::James Clark//Flow Object Class::empty-element")
(declare-flow-object-class document-type
  "UNREGISTERED::James Clark//Flow Object Class::document-type")
(declare-flow-object-class processing-instruction
  "UNREGISTERED::James Clark//Flow Object Class::processing-instruction")
(declare-flow-object-class entity-ref
  "UNREGISTERED::James Clark//Flow Object Class::entity-ref")
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class directory
  "UNREGISTERED::Dazzle//Flow Object Class::directory")
(declare-flow-object-class file-copy
  "UNREGISTERED::Dazzle//Flow Object Class::file-copy")

(element memo
  (sosofo-append
    (make processing-instruction
      data: "xml-stylesheet href=\"note.css\"")
    (make document-type
      name: "note"
      system-id: "note.dtd")
    (make element
      gi: "note"
      attributes: (list (list "on" (attribute-string "date")))
      (process-matching-children "subject")
      (make empty-element
        gi: "mark"
        attributes: '(("kind" "end")))
      (make entity-ref name: "signature"))))

(element subject
  (make element gi: "title" (process-children)))
