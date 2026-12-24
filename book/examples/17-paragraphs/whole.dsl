<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define loose #f)

(element watch
  (make simple-page-sequence
    page-width: 90mm
    page-height: 122pt
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 25pt
    bottom-margin: 25pt
    font-size: 10pt
    line-spacing: 12pt
    (process-children)))

(element night
  (make display-group
    break-before: 'page
    (process-children)))

(element p
  (make paragraph
    (process-children)))

(element signals
  (make paragraph
    keep: (if loose #f 'page)
    lines: 'asis
    font-family-name: "Courier"
    font-size: 8pt
    (process-children)))

(element chart
  (make paragraph
    quadding: 'center
    (process-children)))

(element caption
  (make paragraph
    keep-with-previous?: (not loose)
    font-posture: 'italic
    (process-children)))
