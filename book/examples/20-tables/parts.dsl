<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define thick (make table-border line-thickness: 1.5pt))
(define thin (make table-border line-thickness: 0.3pt))

(element stores
  (make simple-page-sequence
    page-width: 90mm
    page-height: 55mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 8mm
    bottom-margin: 8mm
    font-size: 9pt
    line-spacing: 11pt
    (make table
      before-row-border: thick
      after-row-border: thick
      before-column-border: thick
      after-column-border: thick
      (make table-column column-number: 1 width: 20mm)
      (make table-column column-number: 2 width: 50mm)
      (make table-part
        (process-children)))))

(element head
  (make table-row
    label: 'header
    font-weight: 'bold
    (process-children)))

(element item
  (make table-row
    (process-children)))

(define (cell)
  (make table-cell
    cell-before-column-margin: 3pt
    cell-after-column-margin: 3pt
    cell-after-row-border: thin
    cell-after-column-border: thin
    (process-children)))

(element name (cell))
(element note (cell))

(element p
  (make paragraph
    (process-children)))
