<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (shout text)
  (string-append text "!"))

(element memo
  (literal (substring "a memo" 2)
           (shout "a" "memo")))
