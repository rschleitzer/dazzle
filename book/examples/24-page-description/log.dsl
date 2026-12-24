<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define pale
  (color (color-space
           "ISO/IEC 10179:1996//Color-Space Family::Device RGB")
         0.9 0.9 0.8))

(element log
  (make simple-page-sequence
    page-width: 60mm
    page-height: 25mm
    left-margin: 5mm
    right-margin: 5mm
    top-margin: 8mm
    bottom-margin: 4mm
    header-margin: 3mm
    font-size: 10pt
    line-spacing: 12pt
    left-header: (literal "Log")
    (process-children)))

(element entry
  (make paragraph
    background-color: (if (first-sibling?) pale #f)
    break-before: (if (first-sibling?) #f 'page)
    (literal (attribute-string "id") ": ")
    (process-children)))

(element see
  (make link
    destination: (node-list-address
                   (element-with-id (attribute-string "entry")))
    (make score
      type: 'after
      (literal "the day before"))))
