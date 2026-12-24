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

(define (ids nodes)
  (map id (node-list->list nodes)))

(define (recipes)
  (select-elements (children (current-node)) "recipe"))

(define (soup)  (element-with-id "soup"))
(define (bread) (element-with-id "bread"))
(define (pears) (element-with-id "pears"))

(element cookbook
  (try
    (ids (recipes))
    (ids (node-list (pears) (soup)))
    (ids (node-list (pears) (soup) (pears)))
    (ids (node-list-reverse (recipes)))
    (ids (node-list-head (recipes) 2))
    (ids (node-list-tail (recipes) 2))
    (ids (node-list-sublist (recipes) 1 2))
    (id (node-list-last (recipes)))
    (ids (node-list-remove-duplicates (node-list (pears) (soup) (pears))))
    (ids (node-list-union (pears) (soup) (pears)))
    (ids (node-list-intersection (recipes) (node-list (pears) (soup))))
    (ids (node-list-difference (recipes) (bread)))
    (ids (sort-in-tree-order (node-list (pears) (soup))))
    (node-list-contains? (recipes) (soup))
    (node-list=? (soup) (node-list-first (recipes)))
    (tree-before? (soup) (pears))))
