<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element almanac
  (make simple-page-sequence
    page-width: 105mm
    page-height: 148mm
    left-margin: 15mm
    right-margin: 12mm
    top-margin: 20mm
    bottom-margin: 18mm
    header-margin: 10mm
    footer-margin: 8mm
    font-size: 9pt
    line-spacing: 12pt
    left-header: (literal "The Harbour Almanac")
    right-header: (make sequence
                    font-posture: 'italic
                    (literal "Edition of this winter"))
    center-footer: (make sequence
                     (literal "- ")
                     (page-number-sosofo)
                     (literal " -"))
    (process-children)))

(element (almanac title)
  (make paragraph
    font-size: 16pt
    line-spacing: 20pt
    font-weight: 'bold
    space-after: 12pt
    (process-children)))

(element (chapter title)
  (make paragraph
    font-size: 12pt
    line-spacing: 15pt
    font-weight: 'bold
    space-before: 14pt
    space-after: 4pt
    keep-with-next?: #t
    (process-children)))

(element p
  (make paragraph
    space-after: 4pt
    (process-children)))

(element note
  (make paragraph
    start-indent: 5mm
    font-posture: 'italic
    space-after: 4pt
    (process-children)))
