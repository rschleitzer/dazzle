<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (name-of node)
  (attribute-string "name" node))

(define (type-of field)
  (attribute-string "type" field))

(define (parts name node)
  (node-list->list (select-elements (children node) name)))

(define (quoted text)
  (string-append "\"" text "\""))

;; ---- Blocks: lists of lines ------------------------------------------

(define (indented block)
  (map (lambda (text) (string-append "  " text)) block))

;; A block with a comma behind its last line.
(define (with-comma block)
  (if (null? (cdr block))
      (list (string-append (car block) ","))
      (cons (car block) (with-comma (cdr block)))))

;; The lines of several blocks, a comma between each two.
(define (separated blocks)
  (cond ((null? blocks) '())
        ((null? (cdr blocks)) (car blocks))
        (else (append (with-comma (car blocks))
                      (separated (cdr blocks))))))

;; Blocks between an opening and a closing line.
(define (bracketed open blocks close)
  (append (list open)
          (indented (separated blocks))
          (list close)))

;; ---- The schema as blocks ---------------------------------------------

(define (member-line name value)
  (list (string-append (quoted name) ": " value)))

(define (json-record record)
  (bracketed
    "{"
    (list (member-line "name" (quoted (name-of record)))
          (bracketed
            "\"fields\": {"
            (map (lambda (field)
                   (member-line (name-of field) (quoted (type-of field))))
                 (parts "field" record))
            "}"))
    "}"))

(define (json-schema schema)
  (bracketed
    "{"
    (list (member-line "schema" (quoted (name-of schema)))
          (bracketed
            "\"records\": ["
            (map json-record (parts "record" schema))
            "]"))
    "}"))

(element schema
  (make entity
    system-id: (string-append (name-of (current-node)) ".json")
    (apply sosofo-append
           (map line (json-schema (current-node))))))
