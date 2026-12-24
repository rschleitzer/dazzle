<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element notes
  (make simple-page-sequence
    page-width: 105mm
    page-height: 148mm
    left-margin: 15mm
    right-margin: 15mm
    top-margin: 15mm
    bottom-margin: 15mm
    font-size: 10pt
    line-spacing: 12pt
    (process-children)))

(element head
  (make paragraph
    font-weight: 'bold
    space-before: (display-space 24pt conditional?: #f)
    space-after: 6pt
    (process-children)))

(element p
  (make paragraph
    space-before: 3pt
    space-after: 3pt
    (process-children)))

(element group
  (make display-group
    space-before: 10pt
    space-after: 10pt
    start-indent: 5mm
    (process-children)))
