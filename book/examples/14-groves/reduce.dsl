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

(define (all name)
  (select-elements (descendants (current-node)) name))

(define (amount item)
  (or (string->number (or (attribute-string "amount" item) "")) 0))

(define (dessert? recipe)
  (equal? (attribute-string "course" recipe) "dessert"))

(define (recipe-of node)
  (ancestor "recipe" node))

(element cookbook
  (try
    (node-list-reduce (all "item")
                      (lambda (sum item) (+ sum (amount item)))
                      0)
    (node-list-reduce (all "recipe")
                      (lambda (longest recipe)
                        (max longest (node-list-length (children recipe))))
                      0)
    (node-list-some? dessert? (all "recipe"))
    (node-list-every? dessert? (all "recipe"))
    (ids (node-list-filter dessert? (all "recipe")))
    (node-list-count (all "see"))
    (ids (node-list-map recipe-of (all "see")))
    (ids (node-list-union-map recipe-of (all "see")))
    (names (node-list-map (lambda (recipe) (node-list-first (children recipe)))
                          (all "recipe")))
    (match-element? "recipe" (element-with-id "soup"))
    (match-element? '("cookbook" "recipe") (element-with-id "soup"))
    (match-element? '("recipe" "title") (element-with-id "soup"))))
