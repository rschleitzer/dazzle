<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element memo
  (make simple-page-sequence
    (process-children)))

(element subject
  (make paragraph
    font-size: (string-append "12" "pt")
    (process-children)))

(element para
  (make paragraph
    start-indent: (attribute-string "indent")
    (process-children)))
