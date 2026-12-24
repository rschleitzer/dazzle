<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element recipe
  (process-children))

(element title
  (make paragraph
    (process-children)))

(default
  (empty-sosofo))
