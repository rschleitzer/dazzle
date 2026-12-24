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

(define (all name)
  (select-elements (descendants (current-node)) name))

(define (first-step)
  (node-list-first (all "step")))

(element cookbook
  (try
    (node-list-length (all "item"))
    (node-list-length (all "title"))
    (node-list-length (all '("recipe" "title")))
    (map data (node-list->list (all '("recipe" "title"))))
    (gi (element-with-id "bread"))
    (attribute-string "serves" (element-with-id "bread"))
    (node-list-empty? (element-with-id "cake"))
    (gi (parent (first-step)))
    (gi (ancestor "recipe" (first-step)))
    (id (ancestor "recipe" (first-step)))
    (node-list-empty? (ancestor "note" (first-step)))
    (have-ancestor? "recipe" (first-step))
    (inherited-attribute-string "serves" (first-step))))
