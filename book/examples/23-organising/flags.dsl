<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))

(define draft  #f)
(define paper  "A4")
(define copies 1)
(define size   10pt)

(root
  (let ((shown (debug (list draft paper copies size))))
    (empty-sosofo)))
