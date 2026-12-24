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

(define (count-with-unit items)
  (cond ((node-list-empty? items) 0)
        ((attribute-string "unit" (node-list-first items))
         (+ 1 (count-with-unit (node-list-rest items))))
        (else (count-with-unit (node-list-rest items)))))

(define (ingredient item)
  (let ((amount (attribute-string "amount" item))
        (unit   (attribute-string "unit" item)))
    (string-append (if amount (string-append amount " ") "")
                   (if unit (string-append unit " ") "")
                   (data item))))

(define (has-unit? item)
  (attribute-string "unit" item))

(element cookbook
  (try
    (count-with-unit (all "item"))
    (node-list-length (node-list-filter has-unit? (all "item")))
    (map ingredient
         (node-list->list (children (node-list-first (all "ingredients")))))
    (map (lambda (item) (attribute-string "amount" item))
         (node-list->list (all "item")))))
