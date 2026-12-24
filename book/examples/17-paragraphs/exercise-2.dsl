<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (thin-rule)
  (make rule
    orientation: 'horizontal
    line-thickness: 0.5pt))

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
  (if (= (child-number) 2)
      (make display-group
        start-indent: 8mm
        end-indent: 8mm
        font-size: 9pt
        line-spacing: 11pt
        space-before: 8pt
        space-after: 8pt
        (thin-rule)
        (make paragraph
          space-before: 3pt
          space-after: 3pt
          (process-children))
        (thin-rule))
      (make paragraph
        (process-children))))
