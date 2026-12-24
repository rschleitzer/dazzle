<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element title
  (make paragraph
    font-size: 16pt
    (process-children)))

(element intro (empty-sosofo))
(element note  (empty-sosofo))

(element item
  (make paragraph
    (literal (or (attribute-string "amount") "some"))
    (literal " ")
    (literal (or (attribute-string "unit") ""))
    (literal " ")
    (process-children)))

(element step
  (make paragraph
    (literal (number->string (child-number)) ". ")
    (process-children)))
