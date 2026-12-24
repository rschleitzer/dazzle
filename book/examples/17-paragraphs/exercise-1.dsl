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
  (make paragraph
    first-line-start-indent: (if (first-sibling?)
                                 0pt
                                 (inherited-font-size))
    (process-children)))
