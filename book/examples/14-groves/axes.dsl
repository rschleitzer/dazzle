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

(define (ids nodes)
  (map id (node-list->list nodes)))

(define (bread) (element-with-id "bread"))

(define (first-em)
  (node-list-first (select-elements (descendants (current-node)) "em")))

(define (first-intro)
  (node-list-first (select-elements (descendants (current-node)) "intro")))

(element cookbook
  (try
    (names (ancestors (first-em)))
    (gi (ancestor "recipe" (first-em)))
    (names (preced (bread)))
    (names (follow (bread)))
    (ids (ipreced (bread)))
    (ids (ifollow (bread)))
    (names (rsiblings (bread)))
    (node-list-length (children (first-intro)))
    (names (select-by-class (children (first-intro)) 'element))
    (node-list-length (select-by-class (children (first-intro)) 'data-char))
    (node-list-length (descendants (bread)))
    (node-list-length (subtree (bread)))))
