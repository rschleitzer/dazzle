<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element draft
  (make simple-page-sequence
    page-width: 80mm
    page-height: 60mm
    bottom-margin: 10mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    font-size: 10pt
    line-spacing: 12pt
    (process-children)))

(element title
  (make paragraph
    font-size: 16pt
    line-spacing: 20pt
    font-weight: 'bold
    space-after: 6pt
    (process-children)))

(element p
  (make paragraph
    space-after: 4pt
    (process-children)))
