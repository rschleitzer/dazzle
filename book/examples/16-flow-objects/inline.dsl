<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (sample #!rest content)
  (make paragraph
    space-after: 8pt
    (apply sosofo-append content)))

(root
  (make simple-page-sequence
    page-width: 148mm
    page-height: 105mm
    left-margin: 15mm
    right-margin: 15mm
    top-margin: 12mm
    bottom-margin: 12mm
    font-size: 11pt
    line-spacing: 14pt

    (sample
      (literal "A rule along the line [")
      (make rule
        orientation: 'escapement
        length: 20mm
        line-thickness: 2pt)
      (literal "] and it goes on."))

    (sample
      (literal "A rule across the page [")
      (make rule
        orientation: 'horizontal
        length: 40mm)
      (literal "] and it goes on."))

    (sample
      (literal "Fields: [")
      (make line-field
        field-width: 20mm
        (literal "left"))
      (literal "] [")
      (make line-field
        field-width: 20mm
        field-align: 'center
        (literal "mid"))
      (literal "] [")
      (make line-field
        field-width: 20mm
        field-align: 'end
        (literal "right"))
      (literal "]"))

    (sample
      (literal "Scores: ")
      (make score type: 'before (literal "over"))
      (literal " ")
      (make score type: 'through (literal "through"))
      (literal " ")
      (make score type: 'after (literal "under"))
      (literal " ")
      (make score type: 4pt (literal "at four points")))

    (sample
      (literal "Raised")
      (make sequence
        font-size: 7pt
        position-point-shift: 4pt
        (literal "up"))
      (literal " and lowered")
      (make sequence
        font-size: 7pt
        position-point-shift: -2pt
        (literal "down"))
      (literal ", and one character: [")
      (make character char: #\x)
      (literal "]."))

    (sample
      (literal "Chapter One")
      (make leader (literal "-"))
      (literal "page 1"))))
