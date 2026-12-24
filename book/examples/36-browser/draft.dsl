<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element note
  (make simple-page-sequence
    font-size: 10pt
    (process-children)))

(element title
  (make paragraf
    font-weight: 'bold
    (process-children)))

(element p
  (make paragraph
    space-after: (half 12pt)
    (process-children)))
