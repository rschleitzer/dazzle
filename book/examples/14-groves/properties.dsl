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

(define (soup) (element-with-id "soup"))
(define (bread) (element-with-id "bread"))

(define (first-letter)
  (node-list-first (children (node-list-first (children (soup))))))

(define (attribute-names element)
  (map (lambda (a) (node-property 'name a))
       (node-list->list (attributes element))))

(define (attribute-values element)
  (map data (node-list->list (attributes element))))

(element cookbook
  (try
    (node-property 'gi (soup))
    (node-property 'id (soup))
    (gi (node-property 'parent (soup)))
    (node-list-length (node-property 'content (soup)))
    (node-list-length (node-property 'attributes (soup)))
    (node-property 'char (first-letter))
    (node-property 'gi (first-letter) default: #f)
    (node-property 'colour (soup) default: "no such property")
    (attribute-names (bread))
    (attribute-values (bread))
    (node-property 'implied? (node-list-first (attributes (bread))))
    (data (attribute "serves" (bread)))))
