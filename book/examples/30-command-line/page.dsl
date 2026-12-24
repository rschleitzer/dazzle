<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element letter
  (make simple-page-sequence
    (process-children)))

(element to
  (make paragraph
    font-weight: 'bold
    (process-children)))

(element p
  (make paragraph
    (process-children)))
