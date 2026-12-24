<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element note
  (make simple-page-sequence
    page-width: 60mm
    page-height: 30mm
    left-margin: 5mm
    right-margin: 5mm
    top-margin: 5mm
    bottom-margin: 5mm
    font-size: 10pt
    line-spacing: 12pt
    (process-children)))

(element head
  (make paragraph
    font-weight: 'bold
    (process-children)))

(element p
  (make paragraph
    (process-children)))

(element t
  (make sequence
    font-posture: 'italic
    (process-children)))
