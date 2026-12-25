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
    (process-children)))

(element day
  (make display-group
    break-before: 'page
    (process-children)))

(element head
  (make paragraph
    font-weight: 'bold
    keep-with-next?: #t
    space-after: 6pt
    (process-children)))

(element p
  (make paragraph
    (process-children)))
