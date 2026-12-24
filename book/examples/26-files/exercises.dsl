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

(define (enums)
  (select-elements (children (current-node)) "enum"))

(define (file-of node)
  (string-append (name-of node) ".txt"))

(element schema
  (make directory
    path: "lists"
    (make directory
      path: "enums"
      (process-node-list (enums)))
    (make entity
      system-id: "index.txt"
      (with-mode index (process-node-list (enums))))))

(element enum
  (make entity
    system-id: (file-of (current-node))
    (process-matching-children "value")))

(element value
  (line (name-of (current-node))))

(mode index
  (element enum
    (line "enums/" (file-of (current-node)) ": "
          (number->string
            (node-list-length
              (select-elements (children (current-node)) "value")))
          " values")))
