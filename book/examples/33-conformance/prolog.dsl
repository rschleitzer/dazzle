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

(define (doc)  (node-property 'document-element (current-node)))
(define (sections) (select-elements (children (doc)) "sec"))
(define (ref)  (select-elements (descendants (doc)) "ref"))
(define (names nl) (map gi (node-list->list nl)))

(root
  (try
    (names (select-by-property (children (doc)) 'gi
                               (lambda (name) (equal? name "sec"))))
    (names (q-element '(sec title) (sections)))
    (names (q-class 'element (node-list-first (sections))))
    (names (node-list-property 'parent (sections)))
    (names (referent (node-property 'value (attributes (ref)))))
    (node-list-every? (lambda (node) (equal? (gi node) "sec")) (sections))
    (node-list-reduce (sections) (lambda (count node) (+ count 1)) 0)
    (names (grove-root-path (ref)))
    (property-lookup 'id (node-list-first (sections))
                     (lambda (value) value)
                     (lambda () 'none))))
