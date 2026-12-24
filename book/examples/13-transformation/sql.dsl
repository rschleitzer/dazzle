<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; From a model of records to the tables of a database.

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")

;; ---- Text ---------------------------------------------------------

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (join strings separator)
  (cond ((null? strings) "")
        ((null? (cdr strings)) (car strings))
        (else (string-append (car strings)
                             separator
                             (join (cdr strings) separator)))))

;; ---- The model ----------------------------------------------------

(define (fields record)
  (node-list->list (select-elements (children record) "field")))

(define (required? field)
  (equal? (attribute-string "required" field) "yes"))

;; ---- SQL ----------------------------------------------------------

(define (sql-type field)
  (case (attribute-string "type" field)
    (("text")    "TEXT")
    (("integer") "INTEGER")
    (("date")    "DATE")
    (("ref")     "INTEGER")))

(define (column field)
  (string-append
    "  " (attribute-string "name" field) " " (sql-type field)
    (if (required? field) " NOT NULL" "")
    (if (attribute-string "to" field)
        (string-append " REFERENCES " (attribute-string "to" field) "(id)")
        "")))

(element model
  (make entity
    system-id: (string-append (attribute-string "name") ".sql")
    (line "-- Generated from the model \"" (attribute-string "name")
          "\". Do not edit.")
    (process-children)))

(element record
  (sosofo-append
    (line)
    (process-matching-children "doc")
    (line "CREATE TABLE " (attribute-string "name") " (")
    (line (join (cons "  id INTEGER PRIMARY KEY"
                      (map column (fields (current-node))))
                (string-append "," newline)))
    (line ");")))

(element doc
  (line "-- " (data (current-node))))
