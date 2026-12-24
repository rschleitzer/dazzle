<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element notice
  (make simple-page-sequence
    (process-children)))

(element title
  (make paragraph
    font-size: (heading-size)
    (process-children)))
