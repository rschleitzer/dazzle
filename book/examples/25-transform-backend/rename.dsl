<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class empty-element
  "UNREGISTERED::James Clark//Flow Object Class::empty-element")

(define (attributes-of node)
  (let loop ((names (named-node-list-names (attributes node))))
    (cond ((null? names) '())
          ((attribute-string (car names) node)
           (cons (list (car names) (attribute-string (car names) node))
                 (loop (cdr names))))
          (else (loop (cdr names))))))

;; A list of attributes without the one of a name.
(define (without name attributes)
  (cond ((null? attributes) '())
        ((equal? (car (car attributes)) name)
         (without name (cdr attributes)))
        (else (cons (car attributes)
                    (without name (cdr attributes))))))

;; Everything is copied ...
(default
  (make element
    attributes: (attributes-of (current-node))
    (process-children)))

;; ... but for these.
(element memo
  (make element gi: "article"
    attributes: (cons '("version" "2")
                      (attributes-of (current-node)))
    (process-children)))

(element subject
  (make element gi: "title" (process-children)))

(element p
  (make element gi: "para"
    attributes: (without "remark" (attributes-of (current-node)))
    (process-children)))

(element b
  (make element gi: "emphasis"
    attributes: '(("role" "strong"))
    (process-children)))

(element br
  (make empty-element gi: "break"))
