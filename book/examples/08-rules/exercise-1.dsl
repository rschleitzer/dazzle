<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element title
  (make paragraph
    font-size: 16pt
    (process-children)))

(element intro
  (make paragraph
    (process-children)))

(element item
  (make paragraph
    (literal "- ")
    (process-children)))

(element step
  (make paragraph
    (literal (number->string (child-number)) ". ")
    (process-children)))

(element note
  (make paragraph
    (literal "Note: ")
    (process-children)))

(element em
  (make sequence
    font-posture: 'italic
    (process-children)))
