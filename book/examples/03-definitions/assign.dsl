<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define counter 0)

(root
  (literal (number->string (set! counter (+ counter 1)))))
