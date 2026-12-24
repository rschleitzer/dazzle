<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))

(element memo
  (if (attribute-string "author")
      (literal "a memo")
      (error (debug "a memo without an author"))))
