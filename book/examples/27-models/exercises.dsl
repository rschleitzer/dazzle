<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The workbench: (try ...) reports the value of each of its arguments.
(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))
(define (try #!rest values)
  (let loop ((rest values))
    (if (null? rest)
        (empty-sosofo)
        (let ((shown (debug (car rest))))
          (loop (cdr rest))))))

(define (name-of node)
  (attribute-string "name" node))

(define (parts name node)
  (node-list->list (select-elements (children node) name)))

(define (records schema) (parts "record" schema))
(define (enums schema)   (parts "enum" schema))
(define (values-of enum) (parts "value" enum))

(define (duplicates items)
  (cond ((null? items) '())
        ((member (car items) (cdr items))
         (cons (car items) (duplicates (cdr items))))
        (else (duplicates (cdr items)))))

;; 1. The values of an enumeration must differ.
(define (check-values enum)
  (map (lambda (name)
         (string-append "the value " name " is declared more than once"))
       (duplicates (map name-of (values-of enum)))))

;; 2. The fields, anywhere in the schema, that refer to a record.
(define (referrers record)
  (node-list->list
    (node-list-filter
      (lambda (field)
        (equal? (attribute-string "of" field) (name-of record)))
      (select-elements (descendants (parent record)) "field"))))

(define (full-name field)
  (string-append (name-of (parent field)) "." (name-of field)))

(element schema
  (try
    (duplicates '("open" "paid" "open" "sent" "paid"))
    (check-values (car (enums (current-node))))
    (map full-name (referrers (car (records (current-node)))))
    (map (lambda (record) (length (referrers record)))
         (records (current-node)))))
