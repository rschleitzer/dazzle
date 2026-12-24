<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element memo
(make simple-page-sequence
font-size: 11pt
      (process-children)))

(define (heading-size level)
(case level
((1) 18pt)
(else 11pt)))
