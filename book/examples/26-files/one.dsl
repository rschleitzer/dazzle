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

(element schema
  (sosofo-append
    (line "Reading the schema " (name-of (current-node)) ".")
    (make entity
      system-id: "records.txt"
      (line "The records of " (name-of (current-node)) ":")
      (process-matching-children "record"))
    (line "Wrote records.txt.")))

(element record
  (line "  " (name-of (current-node))))
