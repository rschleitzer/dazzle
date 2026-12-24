<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (literal "The size is "
             (number->string (/ (inherited-font-size) 1pt)))))
