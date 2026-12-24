<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define plain #f)

(element notes
  (make simple-page-sequence
    page-width: 100mm
    page-height: 60mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    (process-children)))

(element p
  (make paragraph
    space-after: 6pt
    (process-children)))

(element listing
  (make paragraph
    font-family-name: "Courier"
    lines: 'asis-wrap
    asis-wrap-indent: (if plain 0pt 12pt)
    asis-wrap-char: (if plain #f #\+)
    (process-children)))
