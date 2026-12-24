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

(define (names nodes)
  (map gi (node-list->list nodes)))

(define (pantry)
  (node-property 'document-element (sgml-parse "stock/pantry.xml")))

(define (stocked)
  (map data (node-list->list (children (pantry)))))

(define (items)
  (select-elements (descendants (current-node)) "item"))

(define (to-buy)
  (node-list-filter
    (lambda (item) (not (member (data item) (stocked))))
    (items)))

(element cookbook
  (try
    (gi (pantry))
    (names (children (pantry)))
    (stocked)
    (attribute-string "amount" (node-list-first (children (pantry))))
    (node-list=? (pantry) (pantry))
    (node-list=? (node-property 'grove-root (pantry)) (current-root))
    (node-list-length (items))
    (map data (node-list->list (to-buy)))))
