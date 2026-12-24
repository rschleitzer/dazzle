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

(define (all name)
  (select-elements (descendants (current-node)) name))

(define (recipes) (all "recipe"))

(define (steps-in recipe)
  (node-list-length (select-elements (descendants recipe) "step")))

(define (refers-to see)
  (element-with-id (attribute-string "ref" see)))

(define (referred)
  (node-list-union-map refers-to (all "see")))

(element cookbook
  (try
    (node-list-reduce (recipes)
                      (lambda (sum recipe) (+ sum (steps-in recipe)))
                      0)
    (ids (referred))
    (ids (node-list-difference (recipes) (referred)))
    (map (lambda (a) (list (node-property 'name a) (data a)))
         (node-list->list (attributes (element-with-id "pears"))))
    (node-list-every? (lambda (see)
                        (not (node-list-empty? (refers-to see))))
                      (all "see"))))
