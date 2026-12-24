<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element list
  (make simple-page-sequence
    (process-children)))

(element title
  (make box
    display?: #t
    box-type: 'border
    line-thickness: 1pt
    (make paragraph
      (process-children))))

(element entry (empty-sosofo))
(element remark (empty-sosofo))
