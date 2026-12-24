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

(define (title-of node)
  (node-list-first (select-elements (children node) "title")))

(element steps
  (try
    (gi)
    (id (parent))
    (node-list-length (children (current-node)))
    (data (title-of (parent)))))
