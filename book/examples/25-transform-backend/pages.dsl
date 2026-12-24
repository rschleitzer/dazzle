<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element memo
  (make simple-page-sequence
    font-size: 12pt
    (process-children)))

(element subject
  (make paragraph
    font-weight: 'bold
    (literal "[")
    (process-children)
    (literal "]")))

(element p (empty-sosofo))
