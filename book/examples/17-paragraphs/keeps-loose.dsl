<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element log
  (make simple-page-sequence
    page-width: 80mm
    page-height: 110pt
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 25pt
    bottom-margin: 25pt
    font-size: 10pt
    line-spacing: 12pt
    widow-count: 1
    orphan-count: 1
    (process-children)))

(element day
  (make display-group
    break-before: 'page
    (process-children)))

(element head
  (make paragraph
    font-weight: 'bold
    (process-children)))

(element p
  (make paragraph
    (process-children)))
