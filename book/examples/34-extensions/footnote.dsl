<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")

(element story
  (make simple-page-sequence
    page-width: 105mm
    page-height: 74mm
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

;; A mark where the note is made, and the note itself as a footnote.
(element note
  (sosofo-append
    (literal "*")
    (make page-footnote
      (make paragraph
        font-size: 7pt
        line-spacing: 9pt
        (literal "* ")
        (process-children)))))
