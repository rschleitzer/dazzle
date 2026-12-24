<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; What the cookbook needs and the pantry does not have.

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (pantry)
  (node-property 'document-element (sgml-parse "stock/pantry.xml")))

(define (stocked? name)
  (node-list-some? (lambda (have) (equal? (data have) name))
                   (children (pantry))))

(element cookbook
  (process-node-list
    (select-elements (descendants (current-node)) "item")))

(element item
  (if (stocked? (data (current-node)))
      (empty-sosofo)
      (line (data (current-node))
            " (for " (id (ancestor "recipe")) ")")))
