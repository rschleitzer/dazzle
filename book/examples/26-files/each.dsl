<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class directory
  "UNREGISTERED::Dazzle//Flow Object Class::directory")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (name-of node)
  (attribute-string "name" node))

(define (records)
  (select-elements (children (current-node)) "record"))

(define (fields record)
  (select-elements (children record) "field"))

(element schema
  (process-matching-children "record"))

(element record
  (make entity
    system-id: (string-append (name-of (current-node)) ".txt")
    (line "Record " (name-of (current-node)))
    (process-matching-children "field")))

(element field
  (line "  " (name-of (current-node)) ": " (attribute-string "type")))
