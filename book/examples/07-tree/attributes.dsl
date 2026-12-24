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

(define (recipes)
  (select-elements (children (current-node)) "recipe"))

(define (soup)  (node-list-first (recipes)))
(define (bread) (node-list-ref (recipes) 1))

(define (title-of node)
  (node-list-first (select-elements (children node) "title")))

(element cookbook
  (try
    (attribute-string "id" (soup))
    (attribute-string "serves" (soup))
    (attribute-string "course" (soup))
    (attribute-string "course" (bread))
    (attribute-string "colour" (soup))
    (id (soup))
    (data (title-of (soup)))
    (data (title-of (bread)))
    (node-list-length (children (title-of (soup))))
    (gi (node-list-first (children (title-of (soup)))))
    (data (node-list-first (children (title-of (soup)))))))
