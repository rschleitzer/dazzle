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

(define (title-of node)
  (node-list-first (select-elements (children node) "title")))

(define (title-string node)
  (data (title-of node)))

(define (steps-of recipe)
  (select-elements (descendants recipe) "step"))

(define (has-note? recipe)
  (not (node-list-empty? (select-elements (children recipe) "note"))))

(define (dessert? recipe)
  (equal? (attribute-string "course" recipe) "dessert"))

(element cookbook
  (try
    (map title-string (node-list->list (recipes)))
    (map (lambda (recipe) (node-list-length (steps-of recipe)))
         (node-list->list (recipes)))
    (map id (node-list->list (node-list-filter has-note? (recipes))))
    (title-string
      (element-with-id
        (attribute-string "ref"
          (node-list-first
            (select-elements (descendants (current-node)) "see")))))
    (map title-string
         (node-list->list (node-list-filter dessert? (recipes))))))
