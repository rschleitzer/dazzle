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

(define (recipes)
  (select-elements (children (current-node)) "recipe"))

(define (soup)
  (node-list-first (recipes)))

(element cookbook
  (try
    (names (children (current-node)))
    (names (recipes))
    (node-list-length (recipes))
    (names (children (soup)))
    (gi (parent (soup)))
    (names (node-list-rest (children (soup))))
    (gi (node-list-ref (children (soup)) 2))
    (node-list-empty? (children (soup)))
    (node-list-empty? (parent (current-node)))))
