<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (size n)
  (cond ((< n 10)  "small")
        ((< n 100) "medium")))

(root
  (literal (size 700)))
