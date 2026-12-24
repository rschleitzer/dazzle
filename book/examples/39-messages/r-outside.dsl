<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define size
  (inherited-font-size))

(element memo
  (make paragraph
    (literal (number->string size))))
