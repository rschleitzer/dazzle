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

(define (how-many name)
  (node-list-length (select-elements (children (current-node)) name)))

(element parcel
  (try
    (attribute-string "kind")
    (attribute-string "KIND")
    (how-many "label")
    (how-many "LABEL")
    (gi (element-with-id "p1"))
    (gi (element-with-id "P1"))
    (gi)
    (id)
    (equal? (gi) "parcel")))
