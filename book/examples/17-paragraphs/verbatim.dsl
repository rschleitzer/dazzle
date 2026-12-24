<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element notes
  (make simple-page-sequence
    page-width: 80mm
    page-height: 80mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 10mm
    font-size: 10pt
    line-spacing: 12pt
    (process-children)))

(element p
  (make paragraph
    space-after: 6pt
    (process-children)))

(element code
  (make paragraph
    font-family-name: "Courier"
    lines: 'asis
    space-after: 6pt
    (process-children)))
