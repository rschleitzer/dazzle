<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element notes
  (make simple-page-sequence
    page-width: 105mm
    page-height: 148mm
    left-margin: 15mm
    right-margin: 15mm
    top-margin: 15mm
    bottom-margin: 15mm
    font-size: 10pt
    line-spacing: 13pt
    quadding: 'justify
    (process-children)))

(element p
  (case (child-number)
    ((1) (make paragraph
           first-line-start-indent: 5mm
           (process-children)))
    ((2) (make paragraph
           start-indent: 10mm
           end-indent: 10mm
           space-before: 8pt
           space-after: 8pt
           (process-children)))
    ((3) (make paragraph
           start-indent: 8mm
           first-line-start-indent: -8mm
           (process-children)))
    (else (make paragraph
            space-before: 8pt
            (process-children)))))
