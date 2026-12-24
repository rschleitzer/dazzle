<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (label node)
  (define prefix "memo ")
  (string-append prefix (gi node)))

(element memo
  (literal (label (current-node))))
