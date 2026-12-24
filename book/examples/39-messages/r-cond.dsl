<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element memo
  (literal (cond ((equal? (attribute-string "kind") "urgent") "now"))
           (case (attribute-string "kind")
             (("urgent") "now"))))
