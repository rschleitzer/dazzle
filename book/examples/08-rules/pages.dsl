<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element title
  (make paragraph
    font-size: 16pt
    (process-children)))

(element step
  (make paragraph
    (process-children)))
