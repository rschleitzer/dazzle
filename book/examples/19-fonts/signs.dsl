<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element signs
  (make simple-page-sequence
    page-width: 105mm
    page-height: 60mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 10mm
    font-family-name: "Times New Roman"
    font-size: 12pt
    line-spacing: 16pt
    (process-children)
    (make paragraph
      (literal "From the stylesheet: "
               (string #\U-20AC)
               " &#8364; "
               (string #\U-03A9)))))

(element sign
  (make paragraph
    (process-children)))
