<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define open #f)

(element log
  (make simple-page-sequence
    page-width: 80mm
    page-height: 110pt
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 25pt
    bottom-margin: 25pt
    font-size: 10pt
    line-spacing: 12pt
    (process-node-list (node-list-first (children (current-node))))))

(element day
  (make box
    display?: #t
    box-type: 'border
    box-open-end?: open
    line-thickness: 1pt
    (process-children)))

(element head
  (make paragraph
    font-weight: 'bold
    keep-with-next?: #t
    start-indent: (+ (inherited-start-indent) 4pt)
    (process-children)))

(element p
  (make paragraph
    start-indent: (+ (inherited-start-indent) 4pt)
    end-indent: (+ (inherited-end-indent) 4pt)
    (process-children)))
