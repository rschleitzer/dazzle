<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class empty-element
  "UNREGISTERED::James Clark//Flow Object Class::empty-element")

;; The attributes of a node as the list (make element) wants: those
;; that have a value, each as a list of its name and its value.
(define (attributes-of node)
  (let loop ((names (named-node-list-names (attributes node))))
    (cond ((null? names) '())
          ((attribute-string (car names) node)
           (cons (list (car names) (attribute-string (car names) node))
                 (loop (cdr names))))
          (else (loop (cdr names))))))

(define (empty? node)
  (node-property 'must-omit-end-tag? node))

(default
  (if (empty? (current-node))
      (make empty-element
        attributes: (attributes-of (current-node)))
      (make element
        attributes: (attributes-of (current-node))
        (process-children))))
