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

(define (first-record)  (car (records (current-node))))
(define (second-record) (car (cdr (records (current-node)))))

(element schema
  (try
    (name-of (current-node))
    (doc-of (current-node))
    (map name-of (records (current-node)))
    (map name-of (enums (current-node)))
    (map name-of (fields (first-record)))
    (map type-of (fields (second-record)))
    (map required? (fields (second-record)))
    (map default-of (fields (second-record)))
    (doc-of (car (fields (first-record))))
    (map (lambda (field)
           (let ((target (target-of field)))
             (and target (string-append (gi target) " " (name-of target)))))
         (fields (second-record)))
    (map name-of (values-of (car (enums (current-node)))))))
