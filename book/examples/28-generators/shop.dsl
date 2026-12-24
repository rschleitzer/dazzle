<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; A generator: from a schema, its types in TypeScript and its tables
;; in SQL.

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class directory
  "UNREGISTERED::Dazzle//Flow Object Class::directory")

;; ---- The language: which letter is the capital of which -------------

(define-language latin
  (toupper (#\a #\A) (#\b #\B) (#\c #\C) (#\d #\D) (#\e #\E) (#\f #\F)
           (#\g #\G) (#\h #\H) (#\i #\I) (#\j #\J) (#\k #\K) (#\l #\L)
           (#\m #\M) (#\n #\N) (#\o #\O) (#\p #\P) (#\q #\Q) (#\r #\R)
           (#\s #\S) (#\t #\T) (#\u #\U) (#\v #\V) (#\w #\W) (#\x #\X)
           (#\y #\Y) (#\z #\Z))
  (tolower (#\A #\a) (#\B #\b) (#\C #\c) (#\D #\d) (#\E #\e) (#\F #\f)
           (#\G #\g) (#\H #\h) (#\I #\i) (#\J #\j) (#\K #\k) (#\L #\l)
           (#\M #\m) (#\N #\n) (#\O #\o) (#\P #\p) (#\Q #\q) (#\R #\r)
           (#\S #\s) (#\T #\t) (#\U #\u) (#\V #\v) (#\W #\w) (#\X #\x)
           (#\Y #\y) (#\Z #\z)))

(declare-default-language latin)

;; ---- Lines -----------------------------------------------------------

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (indent depth)
  (if (= depth 0)
      ""
      (string-append "  " (indent (- depth 1)))))

;; ---- Names ----------------------------------------------------------

(define (join strings separator)
  (cond ((null? strings) "")
        ((null? (cdr strings)) (car strings))
        (else (string-append (car strings)
                             separator
                             (join (cdr strings) separator)))))

;; The words of a name of the model: "unit_price" gives ("unit" "price").
(define (words name)
  (let loop ((rest (string->list name)) (word '()) (done '()))
    (let ((closed (if (null? word)
                      done
                      (cons (list->string (reverse word)) done))))
      (cond ((null? rest) (reverse closed))
            ((equal? (car rest) #\_) (loop (cdr rest) '() closed))
            (else (loop (cdr rest) (cons (car rest) word) done))))))

(define (upper string)
  (list->string (map char-upcase (string->list string))))

(define (capitalized word)
  (string-append (upper (substring word 0 1))
                 (substring word 1 (string-length word))))

(define (pascal-case name)
  (apply string-append (map capitalized (words name))))

(define (camel-case name)
  (let ((all (words name)))
    (apply string-append
           (cons (car all) (map capitalized (cdr all))))))

(define (upper-snake name)
  (upper name))

(define (kebab-case name)
  (join (words name) "-"))

;; ---- Text for the target ---------------------------------------------

;; A text with some of its characters replaced: the table is a list
;; of pairs of a character and the string that takes its place.
(define (replaced text table)
  (apply string-append
         (map (lambda (c)
                (let ((entry (assoc c table)))
                  (if entry (cdr entry) (string c))))
              (string->list text))))

;; "..." as C, TypeScript and many others read it.
(define (c-string text)
  (string-append
    "\""
    (replaced text (list (cons #\\ "\\\\")
                         (cons #\" "\\\"")))
    "\""))

;; '...' as SQL reads it.
(define (sql-string text)
  (string-append
    "'"
    (replaced text (list (cons #\' "''")))
    "'"))

;; Runs of spaces, tabs and line ends become one space; none at the ends.
(define (blank? c)
  (member c (list #\space #\U-0009 #\U-000D #\U-000A)))

(define (normalized text)
  (let loop ((rest (string->list text)) (out '()) (gap #f))
    (cond ((null? rest) (list->string (reverse out)))
          ((blank? (car rest)) (loop (cdr rest) out (not (null? out))))
          (else (loop (cdr rest)
                      (cons (car rest) (if gap (cons #\space out) out))
                      #f)))))

;; ---- The model, as the rules want to see it -------------------------

(define (name-of node)
  (attribute-string "name" node))

(define (doc-of node)
  (let ((doc (select-elements (children node) "doc")))
    (if (node-list-empty? doc)
        #f
        (data doc))))

(define (parts name node)
  (node-list->list (select-elements (children node) name)))

(define (records schema) (parts "record" schema))
(define (enums schema)   (parts "enum" schema))
(define (fields record)  (parts "field" record))
(define (values-of enum) (parts "value" enum))

(define (type-of field)
  (attribute-string "type" field))

(define (required? field)
  (equal? (attribute-string "required" field) "yes"))

(define (default-of field)
  (attribute-string "default" field))

(define (target-of field)
  (let ((of (attribute-string "of" field)))
    (and of (element-with-id of))))

(define (has-default? field)
  (if (default-of field) #t #f))

(define (some? good? items)
  (and (not (null? items))
       (or (good? (car items))
           (some? good? (cdr items)))))

;; ---- TypeScript -------------------------------------------------------

(define (ts-type-name node)
  (pascal-case (name-of node)))

(define (ts-property field)
  (if (equal? (type-of field) "ref")
      (string-append (camel-case (name-of field)) "Id")
      (camel-case (name-of field))))

(define (ts-type field)
  (case (type-of field)
    (("text" "date") "string")
    (("integer" "ref") "number")
    (("enum") (ts-type-name (target-of field)))
    (else (error (string-append "no TypeScript type for "
                                (type-of field))))))

;; The default of a field as TypeScript writes the value.
(define (ts-value field)
  (case (type-of field)
    (("integer") (default-of field))
    (("enum") (string-append (ts-type-name (target-of field))
                             "."
                             (pascal-case (default-of field))))
    (else (c-string (default-of field)))))

;; The description of a node as a comment, or nothing.
(define (ts-comment node depth)
  (if (doc-of node)
      (line (indent depth) "/** " (normalized (doc-of node)) " */")
      (empty-sosofo)))

(define (ts-defaults record)
  (if (some? has-default? (fields record))
      (sosofo-append
        (line)
        (line "export const " (camel-case (name-of record))
              "Defaults: Partial<" (ts-type-name record) "> = {")
        (apply sosofo-append
               (map (lambda (field)
                      (if (has-default? field)
                          (line (indent 1) (ts-property field) ": "
                                (ts-value field) ",")
                          (empty-sosofo)))
                    (fields record)))
        (line "};"))
      (empty-sosofo)))

(mode ts
  (element enum
    (sosofo-append
      (line)
      (ts-comment (current-node) 0)
      (line "export enum " (ts-type-name (current-node)) " {")
      (process-matching-children "value")
      (line "}")))

  (element value
    (sosofo-append
      (ts-comment (current-node) 1)
      (line (indent 1) (pascal-case (name-of (current-node)))
            " = " (c-string (name-of (current-node))) ",")))

  (element record
    (sosofo-append
      (line)
      (ts-comment (current-node) 0)
      (line "export interface " (ts-type-name (current-node)) " {")
      (line (indent 1) "id: number;")
      (process-matching-children "field")
      (line "}")
      (ts-defaults (current-node))))

  (element field
    (sosofo-append
      (ts-comment (current-node) 1)
      (line (indent 1)
            (ts-property (current-node))
            (if (required? (current-node)) "" "?")
            ": "
            (ts-type (current-node))
            ";"))))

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

;; ---- The files ---------------------------------------------------------

(define (notice comment schema)
  (line comment " Generated from the schema " (name-of schema)
        ". Do not edit."))

(element schema
  (make directory
    path: "generated"
    (make entity
      system-id: (string-append (name-of (current-node)) ".ts")
      (notice "//" (current-node))
      (with-mode ts (process-children)))
    (make entity
      system-id: (string-append (name-of (current-node)) ".sql")
      (notice "--" (current-node))
      (with-mode sql (process-matching-children "record")))))

;; The description of the schema is in no file.
(element doc (empty-sosofo))
