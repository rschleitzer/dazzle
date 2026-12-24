<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (name-of node)
  (attribute-string "name" node))

(define (join strings separator)
  (cond ((null? strings) "")
        ((null? (cdr strings)) (car strings))
        (else (string-append (car strings)
                             separator
                             (join (cdr strings) separator)))))

(define (text string)
  (make formatting-instruction data: string))

;; The first way: the names are strings, and join puts them together.
(define (field-names record)
  (map name-of
       (node-list->list (select-elements (children record) "field"))))

(element schema
  (sosofo-append
    (process-matching-children "record")
    (with-mode ruled (process-matching-children "record"))))

(element record
  (line (name-of (current-node))
        "(" (join (field-names (current-node)) ", ") ")"))

;; The second way: each field writes itself, and asks whether it is
;; the last.
(mode ruled
  (element record
    (sosofo-append
      (text (name-of (current-node)))
      (text "(")
      (process-matching-children "field")
      (line ")")))

  (element field
    (sosofo-append
      (text (name-of (current-node)))
      (if (last-sibling?)
          (empty-sosofo)
          (text ", ")))))
