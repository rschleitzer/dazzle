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

(define (header-file record)
  (string-append (name-of record) ".h"))

(element schema
  (make directory
    path: "generated"
    (make entity
      system-id: "README.txt"
      (line "Generated from the schema " (name-of (current-node)) ".")
      (line "Do not edit anything in this directory."))
    (make directory
      path: "sql"
      (make entity
        system-id: (string-append (name-of (current-node)) ".sql")
        (with-mode sql (process-node-list (records)))))
    (make directory
      path: "include"
      (with-mode c (process-node-list (records))))))

(mode sql
  (element record
    (line "-- table " (name-of (current-node)))))

(mode c
  (element record
    (make entity
      system-id: (header-file (current-node))
      (line "/* struct " (name-of (current-node)) " */"))))
