<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; Looks for what the document type of schemas cannot rule out, and
;; writes a line for each problem. Writes nothing for a sound model.

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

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

;; ---- Small tools ----------------------------------------------------

;; The members of a list that occur again further on.
(define (duplicates items)
  (cond ((null? items) '())
        ((member (car items) (cdr items))
         (cons (car items) (duplicates (cdr items))))
        (else (duplicates (cdr items)))))

(define (every? good? items)
  (or (null? items)
      (and (good? (car items))
           (every? good? (cdr items)))))

(define letters (string->list "abcdefghijklmnopqrstuvwxyz"))
(define others  (string->list "0123456789_"))

;; A name as the generators expect it: small letters, digits and
;; underscores, a letter first.
(define (plain-name? name)
  (let ((characters (string->list name)))
    (and (member (car characters) letters)
         (every? (lambda (c) (or (member c letters) (member c others)))
                 characters))))

;; ---- The checks: each gives a list of sentences ---------------------

(define (check-name node)
  (if (plain-name? (name-of node))
      '()
      (list (string-append "the name " (name-of node)
                           " is not in small letters with underscores"))))

(define (check-target field)
  (let ((type   (type-of field))
        (target (target-of field)))
    (cond ((equal? type "ref")
           (if (and target (equal? (gi target) "record"))
               '()
               '("a ref needs an \"of\" that names a record")))
          ((equal? type "enum")
           (if (and target (equal? (gi target) "enum"))
               '()
               '("an enum needs an \"of\" that names an enum")))
          (target
           (list (string-append "\"of\" means nothing for the type " type)))
          (else '()))))

(define (check-default field)
  (let ((type    (type-of field))
        (default (default-of field))
        (target  (target-of field)))
    (cond ((not default) '())
          ((and (equal? type "integer") (not (string->number default)))
           (list (string-append "the default " default " is not a number")))
          ((and (equal? type "enum")
                target
                (equal? (gi target) "enum")
                (not (member default (map name-of (values-of target)))))
           (list (string-append "the default " default " is not a value of "
                                (name-of target))))
          (else '()))))

(define (check-field field)
  (append (check-name field)
          (check-target field)
          (check-default field)))

(define (check-twice record)
  (map (lambda (name)
         (string-append "the field " name " is declared more than once"))
       (duplicates (map name-of (fields record)))))

;; ---- The report ------------------------------------------------------

;; A line for each sentence, with the place in front.
(define (report place sentences)
  (apply sosofo-append
         (map (lambda (sentence) (line place ": " sentence))
              sentences)))

(element schema
  (process-children))

(element enum
  (report (string-append "enum " (name-of (current-node)))
          (check-name (current-node))))

(element record
  (sosofo-append
    (report (string-append "record " (name-of (current-node)))
            (append (check-name (current-node))
                    (check-twice (current-node))))
    (process-matching-children "field")))

(element field
  (report (string-append "record " (name-of (parent))
                         ", field " (name-of (current-node)))
          (check-field (current-node))))

(element doc (empty-sosofo))
