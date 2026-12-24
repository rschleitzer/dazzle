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
    line-spacing: 12pt
    (process-children)))

(element p
  (case (child-number)
    ((1) (make paragraph
           space-after: 10pt
           (process-children)))
    ((2) (make paragraph
           space-after: 10pt
           min-leading: 0pt
           (process-children)))
    ((3) (make paragraph
           space-after: 10pt
           min-leading: 2pt
           (process-children)))
    (else (make paragraph
            min-post-line-spacing: 5pt
            (process-children)))))

(element loud
  (make sequence
    font-size: 20pt
    (process-children)))
