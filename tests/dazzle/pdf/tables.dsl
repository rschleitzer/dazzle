<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; Tables over pages: the table's own lines where it goes on -- under its
;; last row of a page, over its head set again on the next --; a row
;; higher than a page, set in parts; and a word wider than its column,
;; which is parted where its line ends.
(element doc
  (make simple-page-sequence
    page-width: 100mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    footer-margin: 4mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    center-footer: (page-number-sosofo)
    (process-children)))
(element p (make paragraph space-before: 4pt space-after: 4pt (process-children)))
;; the frame of the table is the table's: a line of 1.5pt around it
(element tab (make table
  before-row-border: (make table-border line-thickness: 1.5pt)
  after-row-border: (make table-border line-thickness: 1.5pt)
  before-column-border: (make table-border line-thickness: 1.5pt)
  after-column-border: (make table-border line-thickness: 1.5pt)
  (make table-column column-number: 1 width: 18mm)
  (make table-column column-number: 2 width: 31mm)
  (make table-column column-number: 3 width: 31mm)
  (make table-part (process-children))))
(element head (make table-row label: 'header font-weight: 'bold (process-children)))
(element row (make table-row (process-children)))
(element c (make table-cell cell-before-row-margin: 2pt cell-after-row-margin: 2pt
  cell-before-column-margin: 3pt cell-after-column-margin: 3pt
  cell-after-row-border: (make table-border line-thickness: 0.3pt)
  cell-after-column-border: (make table-border line-thickness: 0.3pt)
  (process-children)))
(element (head c) (make table-cell cell-before-row-margin: 2pt cell-after-row-margin: 2pt
  cell-before-column-margin: 3pt cell-after-column-margin: 3pt
  cell-background?: #t
  background-color: (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB") 0.85 0.85 0.85)
  cell-after-row-border: (make table-border line-thickness: 0.3pt)
  cell-after-column-border: (make table-border line-thickness: 0.3pt)
  (process-children)))
(element (c p) (make paragraph space-after: 3pt (process-children)))
(element (c pre) (make paragraph lines: 'asis font-family-name: "Courier" font-size: 7pt line-spacing: 9pt (process-children)))
;; a table in a cell
(element (c tab) (make table
  (make table-column column-number: 1 width: 12mm)
  (make table-column column-number: 2 width: 12mm)
  (make table-part (process-children))))
(element (c tab row c) (make table-cell
  cell-before-row-border: #t cell-after-row-border: #t cell-before-column-border: #t cell-after-column-border: #t
  (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
