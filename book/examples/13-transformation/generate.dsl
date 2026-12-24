<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; From a model of records to a database schema and a C header.

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class directory
  "UNREGISTERED::Dazzle//Flow Object Class::directory")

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

(define (name-of node)
  (attribute-string "name" node))

(define (fields record)
  (node-list->list (select-elements (children record) "field")))

(define (required? field)
  (equal? (attribute-string "required" field) "yes"))

(define (file extension)
  (string-append (name-of (current-node)) extension))

;; ---- The files ----------------------------------------------------

(element model
  (make directory
    path: "generated"
    (make entity
      system-id: (file ".sql")
      (line "-- Generated from the model \"" (name-of (current-node))
            "\". Do not edit.")
      (with-mode sql (process-children)))
    (make entity
      system-id: (file ".h")
      (line "/* Generated from the model \"" (name-of (current-node))
            "\". Do not edit. */")
      (with-mode c (process-children)))))

;; ---- SQL ----------------------------------------------------------

(define (sql-type field)
  (case (attribute-string "type" field)
    (("text")    "TEXT")
    (("integer") "INTEGER")
    (("date")    "DATE")
    (("ref")     "INTEGER")))

(define (column field)
  (string-append
    "  " (name-of field) " " (sql-type field)
    (if (required? field) " NOT NULL" "")
    (if (attribute-string "to" field)
        (string-append " REFERENCES " (attribute-string "to" field) "(id)")
        "")))

(mode sql
  (element record
    (sosofo-append
      (line)
      (process-matching-children "doc")
      (line "CREATE TABLE " (name-of (current-node)) " (")
      (line (join (cons "  id INTEGER PRIMARY KEY"
                        (map column (fields (current-node))))
                  (string-append "," newline)))
      (line ");")))

  (element doc
    (line "-- " (data (current-node)))))

;; ---- C ------------------------------------------------------------

(define (c-declaration field)
  (case (attribute-string "type" field)
    (("text" "date") (string-append "const char *" (name-of field)))
    (("integer")     (string-append "long " (name-of field)))
    (("ref")         (string-append "struct " (attribute-string "to" field)
                                    " *" (name-of field)))))

(mode c
  (element record
    (sosofo-append
      (line)
      (process-matching-children "doc")
      (line "struct " (name-of (current-node)) " {")
      (line "    long id;")
      (process-matching-children "field")
      (line "};")))

  (element field
    (line "    " (c-declaration (current-node)) ";"
          (if (required? (current-node)) "" "  /* optional */")))

  (element doc
    (line "/* " (data (current-node)) " */")))
