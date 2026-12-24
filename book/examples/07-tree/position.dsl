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

(define (all name)
  (select-elements (descendants (current-node)) name))

(define (pears) (element-with-id "pears"))
(define (last-item) (node-list-last (all "item")))

(element cookbook
  (try
    (child-number (pears))
    (child-number (last-item))
    (element-number (last-item))
    (first-sibling? (pears))
    (last-sibling? (pears))
    (map child-number (node-list->list (all "step")))))
