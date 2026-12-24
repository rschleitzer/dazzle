<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-characteristic justify-squeeze
  "UNREGISTERED::Dazzle//Characteristic::justify-squeeze" 0)

;; In thousandths of a space; set from the command line.
(define squeeze 0)

(element leaflet
  (make simple-page-sequence
    page-width: 108mm
    page-height: 80mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    (process-children)))

(element p
  (make paragraph
    quadding: 'justify
    justify-squeeze: squeeze
    (process-children)))
