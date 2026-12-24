<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (process-matching-children "recipe"))

(element recipe
  (sosofo-append
    (literal (number->string (child-number)) " ")
    (process-matching-children "title")
    (literal "; ")))
