(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class directory
  "UNREGISTERED::Dazzle//Flow Object Class::directory")

(define (create-file filename content)
  (make entity
    system-id: filename
    (make formatting-instruction
      data: content)))

(define (name-of node)
  (attribute-string "name" node))

(define (name-of-link node)
  (name-of
    (element-with-id
      (attribute-string "of" node))))

(define (type-of node)
  (let ((type (attribute-string "type" node)))
    (case type
      (("date") "str")
      (("ref") (name-of-link node))
      (else type))))

(define (apply-to nodelist proc)
  (apply
    string-append
    (map
      proc
      (node-list->list nodelist))))

(define (apply-to-fields proc)
  (apply-to
    (select-elements (children (current-node)) "field")
    proc))

(define (apply-to-records proc)
  (apply-to
    (select-elements (children (current-node)) "record")
    proc))

(define (apply-to-lists proc)
  (apply-to
    (select-elements (children (current-node)) "list")
    proc))

(define (has-lists? node)
  (not (node-list-empty? (select-elements (children node) "list"))))

(define (ref-field? node)
  (string=? "ref" (attribute-string "type" node)))

(define (apply-to-ref-fields proc)
  (apply-to
    (node-list-filter
      ref-field?
      (select-elements (children (current-node)) "field"))
    proc))
