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
      (literal "Press ")
      (make box
        box-type: 'border
        line-thickness: 1pt
        (literal "Enter"))
      (literal " to go on."))

    (make box
      display?: #t
      box-type: 'border
      line-thickness: 1pt
      (sample (literal "A paragraph in a displayed box.")))

    (make sideline
      (sample (literal "A paragraph with a sideline.")))

    (make side-by-side
      (make side-by-side-item
        (sample (literal "The left of two.")))
      (make side-by-side-item
        (sample (literal "The right of two."))))

    (sample
      (literal "A line with a note ")
      (make marginalia (literal "for the margin"))
      (literal " in it."))))
