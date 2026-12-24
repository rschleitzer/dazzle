<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; How many lines a page holds.
(define page-lines 10)

(element orders
  (make simple-page-sequence
    page-width: 90mm
    page-height: (+ 16mm (* page-lines 11pt))
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 8mm
    bottom-margin: 8mm
    font-size: 9pt
    line-spacing: 11pt
    (process-children)))

(element title
  (make paragraph
    font-weight: 'bold
    keep-with-next?: #t
    (process-children)))

(element watch
  (make table
    (make table-column column-number: 1 width: 20mm)
    (make table-column column-number: 2 width: 50mm)
    (make table-row
      (process-children))))

(element name (make table-cell (process-children)))
(element duty (make table-cell (process-children)))

(element p
  (make paragraph
    (process-children)))
