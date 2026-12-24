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
    (process-children)))

(element p
  (make paragraph
    quadding: (list-ref '(start end center justify)
                        (- (child-number) 1))
    space-after: 8pt
    (process-children)))
