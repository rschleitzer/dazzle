<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element title
  (string-append "Recipe: " (data (current-node))))
