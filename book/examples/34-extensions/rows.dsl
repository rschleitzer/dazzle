<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-characteristic min-row-height
  "UNREGISTERED::Dazzle//Characteristic::min-row-height" 0pt)

(declare-characteristic row-height
  "UNREGISTERED::Dazzle//Characteristic::row-height" 0pt)

(define (cell text)
  (make table-cell
    (make paragraph
      (literal text))))

(element leaflet
  (make simple-page-sequence
    page-width: 120mm
    page-height: 80mm
    left-margin: 10mm
    top-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    (make table
      (make table-column width: 30mm)
      (make table-column width: 30mm)
      (make table-row
        (cell "as high as") (cell "its text"))
      (make table-row
        min-row-height: 20pt
        (cell "at least") (cell "20pt"))
      (make table-row
        row-height: 30pt
        (cell "exactly") (cell "30pt"))
      (make table-row
        (cell "as high as") (cell "its text")))))
