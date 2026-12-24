<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; What the engine checks of a flow object, and what it does not.

(element doc
  (make simple-page-sequence
    (process-children)))

;; A symbol of another characteristic: taken.
(element title
  (make paragraph
    quadding: 'bold
    (process-children)))

(element sec
  (process-children))

;; A symbol of no characteristic, a characteristic the class has not,
;; and a class the engine has not: each is reported.
(element p
  (make paragraph
    quadding: 'leftish
    page-n-columns: 2
    (process-children)))

(element em
  (make multi-line-inline-note
    (process-children)))

;; A flow object where it cannot stand: a cell without a table.
(element ref
  (make table-cell
    (literal "there")))
