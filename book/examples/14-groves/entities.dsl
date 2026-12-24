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

(define (picture n)
  (node-list-ref (children (current-node)) n))

(define (doctype)
  (node-property 'governing-doctype (current-root)))

(element album
  (try
    (data (node-list-first (children (current-node))))
    (attribute-string "file" (picture 1))
    (entity-system-id (attribute-string "file" (picture 1)))
    (entity-notation (attribute-string "file" (picture 1)))
    (entity-type "soup")
    (entity-public-id "soup")
    (entity-type "maker")
    (entity-text "maker")
    (entity-system-id "cake")
    (notation-system-id "png")
    (notation-public-id "png")
    (notation-public-id "jpeg")
    (named-node-list-names (node-property 'notations (doctype)))
    (named-node-list-names (node-property 'general-entities (doctype)))))
