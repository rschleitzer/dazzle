<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))

(define paper "A4")
(define paper "A5")

(root
  (let ((shown (debug paper)))
    (empty-sosofo)))
