<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(define (break)
  (make formatting-instruction data: newline))

(define (block name)
  (sosofo-append
    (make element gi: name (process-children))
    (break)))

(element log
  (sosofo-append
    (make element gi: "body"
      (break)
      (process-children))
    (break)))

(element title (block "h1"))

(element entry (block "p"))

(element signals (block "pre"))

(element ship
  (make element gi: "i" (process-children)))
