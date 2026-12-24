<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element recipe
  (process-matching-children "steps"))

(element step
  (literal "step "))
