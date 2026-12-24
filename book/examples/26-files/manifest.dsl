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

;; ---- The names of the files, in one place --------------------------

(define (sql-file schema)
  (string-append "sql/" (name-of schema) ".sql"))

(define (header-file record)
  (string-append "include/" (name-of record) ".h"))

(define (all-files schema)
  (append
    (list "MANIFEST" (sql-file schema))
    (map header-file
         (node-list->list (select-elements (children schema) "record")))))

;; ---- The files ------------------------------------------------------

(element schema
  (make directory
    path: "out"
    (make entity
      system-id: "MANIFEST"
      (apply sosofo-append (map line (all-files (current-node)))))
    (make directory path: "sql" (empty-sosofo))
    (make directory path: "include" (empty-sosofo))
    (make entity
      system-id: (sql-file (current-node))
      (with-mode sql (process-node-list (records))))
    (with-mode c (process-node-list (records)))))

(mode sql
  (element record
    (line "-- table " (name-of (current-node)))))

(mode c
  (element record
    (make entity
      system-id: (header-file (current-node))
      (line "/* struct " (name-of (current-node)) " */"))))
