<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-characteristic hyphenation-zone
  "UNREGISTERED::Dazzle//Characteristic::hyphenation-zone" 0pt)

;; A text with soft hyphens (U+00AD), the places where a word may be
;; divided.
(define (text)
  (literal "The harbour&#173;master keeps a list of every boat that lies "
           "at the quay over&#173;night and of the hour it came in."))

(element leaflet
  (make simple-page-sequence
    page-width: 74mm
    page-height: 80mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    (make paragraph
      space-after: 6pt
      (text))
    (make paragraph
      hyphenation-zone: 40pt
      (text))))
