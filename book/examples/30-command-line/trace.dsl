<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (half n)
  (/ n 2))

(define (label node)
  (string-append "p" (half (child-number node))))

(element p
  (literal (label (current-node))))
