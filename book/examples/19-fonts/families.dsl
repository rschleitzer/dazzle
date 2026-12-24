<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element families
  (make simple-page-sequence
    (process-children)))

(element family
  (make paragraph
    font-family-name: (data (current-node))
    (process-children)))
