<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-characteristic letter-spacing
  "UNREGISTERED::Dazzle//Characteristic::letter-spacing" 0pt)

(declare-characteristic text-line-height
  "UNREGISTERED::Dazzle//Characteristic::text-line-height" 0pt)

(declare-characteristic text-descent
  "UNREGISTERED::Dazzle//Characteristic::text-descent" 0pt)

(declare-characteristic line-height-factor
  "UNREGISTERED::Dazzle//Characteristic::line-height-factor" 0)

(define (three-lines text)
  (sosofo-append
    (literal text " one")
    (make paragraph-break)
    (literal text " two")
    (make paragraph-break)
    (literal text " three")))

(element leaflet
  (make simple-page-sequence
    page-width: 120mm
    page-height: 120mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    (make paragraph
      space-after: 6pt
      quadding: 'end
      (literal "harbour wall")
      (make paragraph-break)
      (make sequence
        letter-spacing: 1pt
        (literal "harbour wall"))
      (make paragraph-break)
      (make sequence
        letter-spacing: -0.3pt
        (literal "harbour wall")))
    (make paragraph
      space-after: 6pt
      (three-lines "plain"))
    (make paragraph
      space-after: 6pt
      line-height-factor: 1500
      (three-lines "by factor"))
    (make paragraph
      line-height-factor: 1000
      (literal "a line")
      (make paragraph-break)
      (literal "a line with a ")
      (make sequence
        text-line-height: 24pt
        text-descent: 8pt
        (literal "tall run"))
      (make paragraph-break)
      (literal "a line"))))
