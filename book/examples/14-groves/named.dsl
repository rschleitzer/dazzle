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

(define (with-ids)
  (node-property 'elements (current-root)))

(define (doctype)
  (node-property 'governing-doctype (current-root)))

(element cookbook
  (try
    (named-node-list? (with-ids))
    (named-node-list? (children (current-node)))
    (node-list-length (with-ids))
    (named-node-list-names (with-ids))
    (gi (named-node "bread" (with-ids)))
    (node-list-empty? (named-node "cake" (with-ids)))
    (node-property 'name (doctype))
    (named-node-list-names (node-property 'element-types (doctype)))))
