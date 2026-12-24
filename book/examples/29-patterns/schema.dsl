<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

<!-- The document type of schemas, as procedures. -->

<style-sheet>
<style-specification id="schema">
<style-specification-body>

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

</style-specification-body>
</style-specification>
</style-sheet>
