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

(define (class node)
  (node-property 'class-name node))

(define (soup) (element-with-id "soup"))

(define (soup-title)
  (node-list-first (children (soup))))

(element cookbook
  (try
    (class (current-node))
    (class (soup))
    (class (node-list-first (children (soup-title))))
    (class (node-list-first (attributes (soup))))
    (class (current-root))
    (node-list-empty? (parent (current-node)))
    (class (node-property 'origin (current-node)))
    (gi (node-property 'document-element (current-root)))
    (node-list-length (children (current-root)))
    (gi (current-root))))
