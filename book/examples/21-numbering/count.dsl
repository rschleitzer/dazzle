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

;; The section "Patching the Tube" and its title.
(define (patch)
  (element-with-id "patch"))
(define (heading)
  (select-elements (children (patch)) "title"))

(root
  (try
    (data (heading))
    (child-number (patch))
    (element-number (patch))
    (child-number (heading))
    (element-number (heading))
    (ancestor-child-number "section" (patch))
    (ancestor-child-number "section" (heading))
    (ancestor-child-number "chapter" (heading))
    (hierarchical-number-recursive "section" (patch))
    (hierarchical-number-recursive "section" (heading))
    (hierarchical-number '("section" "section") (heading))
    (hierarchical-number '("handbook" "section") (heading))
    (element-number-list '("section" "para") (heading))
    (element-number-list '("handbook" "title") (heading))
    (first-sibling? (patch))
    (first-sibling? (heading))
    (last-sibling? (patch))
    (absolute-first-sibling? (patch))
    (absolute-first-sibling? (heading))
    (absolute-last-sibling? (heading))))
