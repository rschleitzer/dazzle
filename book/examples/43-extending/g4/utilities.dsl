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

(define (type-of node)
  (let ((type (attribute-string "type" node)))
    (if (string=? type "date")
        "str"
        type)))

(define (apply-to-fields proc)
  (apply
    string-append
    (map
      proc
      (node-list->list
        (select-elements (children (current-node)) "field")))))

(define (apply-to-records proc)
  (apply
    string-append
    (map
      proc
      (node-list->list
        (select-elements (children (current-node)) "record")))))
