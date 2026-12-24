<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY text.dsl   SYSTEM "text.dsl"   CDATA DSSSL>
  <!ENTITY schema.dsl SYSTEM "schema.dsl" CDATA DSSSL>
]>

<!-- A schema as tables of SQL. -->

<style-sheet>
<style-specification id="sql" use="text schema">
<style-specification-body>

(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class directory
  "UNREGISTERED::Dazzle//Flow Object Class::directory")

;; ---- SQL --------------------------------------------------------------

(define sql-reserved
  '("check" "default" "group" "order" "select" "table" "user" "where"))

;; A name that is a word of SQL is put between quotation marks.
(define (sql-name name)
  (if (member name sql-reserved)
      (string-append "\"" name "\"")
      name))

(define (sql-column-name field)
  (sql-name (if (equal? (type-of field) "ref")
                (string-append (name-of field) "_id")
                (name-of field))))

(define (sql-type field)
  (case (type-of field)
    (("text" "enum") "TEXT")
    (("integer" "ref") "INTEGER")
    (("date") "DATE")
    (else (error (string-append "no SQL type for " (type-of field))))))

(define (sql-default field)
  (cond ((not (default-of field)) "")
        ((equal? (type-of field) "integer")
         (string-append " DEFAULT " (default-of field)))
        (else
         (string-append " DEFAULT " (sql-string (default-of field))))))

;; What a column says about the values it takes.
(define (sql-constraint field)
  (case (type-of field)
    (("ref")
     (string-append " REFERENCES "
                    (sql-name (name-of (target-of field))) " (id)"))
    (("enum")
     (string-append " CHECK (" (sql-column-name field) " IN ("
                    (join (map sql-string
                               (map name-of (values-of (target-of field))))
                          ", ")
                    "))"))
    (else "")))

(define (sql-column field)
  (string-append (indent 2)
                 (sql-column-name field)
                 " "
                 (sql-type field)
                 (if (required? field) " NOT NULL" "")
                 (sql-default field)
                 (sql-constraint field)))

(mode sql
  (element record
    (sosofo-append
      (line)
      (if (doc-of (current-node))
          (line "-- " (normalized (doc-of (current-node))))
          (empty-sosofo))
      (line "CREATE TABLE " (sql-name (name-of (current-node))) " (")
      (line (join (cons (string-append (indent 2) "id INTEGER PRIMARY KEY")
                        (map sql-column (fields (current-node))))
                  (string-append "," newline)))
      (line ");"))))

;; The file of the tables. Called where the schema is the current node.
(define (sql-file)
  (make entity
    system-id: (string-append (name-of (current-node)) ".sql")
    (notice "--" (name-of (current-node)))
    (with-mode sql (process-matching-children "record"))))

;; The description of the schema is in no file.
(element doc (empty-sosofo))

</style-specification-body>
</style-specification>
<external-specification id="text"   document="text.dsl"   specid="text">
<external-specification id="schema" document="schema.dsl" specid="schema">
</style-sheet>
