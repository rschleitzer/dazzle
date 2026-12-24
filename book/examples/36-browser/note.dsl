<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element note
  (make simple-page-sequence
    page-width: 105mm
    page-height: 148mm
    left-margin: 15mm
    right-margin: 15mm
    top-margin: 15mm
    bottom-margin: 15mm
    font-family-name: "Helvetica"
    font-size: 10pt
    line-spacing: 13pt
    (process-children)))

(element title
  (make paragraph
    font-size: 14pt
    line-spacing: 18pt
    font-weight: 'bold
    space-after: 8pt
    (process-children)))

(element p
  (make paragraph
    space-after: 6pt
    (process-children)))

(element em
  (make sequence
    font-posture: 'italic
    (process-children)))
