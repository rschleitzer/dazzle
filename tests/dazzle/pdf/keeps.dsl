<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; What stays together: keep-with-next?, keep-with-previous? and keep: on
;; paragraphs, groups and a table, the head of a table with the first row
;; of its body. A page holds fourteen lines; every part begins a page, and
;; its lines of filling end as close to the foot as the part needs.
(element doc
  (make simple-page-sequence
    page-width: 100mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    footer-margin: 4mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    center-footer: (page-number-sosofo)
    (process-children)))
(element s (make display-group break-before: 'page (process-children)))
(element f (make paragraph lines: 'asis font-size: 8pt (process-children)))
(element h (make paragraph font-weight: 'bold keep-with-next?: #t (process-children)))
(element p (make paragraph (process-children)))
;; a listing: on one page where a page holds it
(element pre (make paragraph lines: 'asis font-family-name: "Courier" keep: 'page (process-children)))
(element fig (make paragraph quadding: 'center (process-children)))
(element cap (make paragraph font-posture: 'italic keep-with-previous?: #t (process-children)))
;; a group that stays with what follows it, one that stays whole, and one
;; that says nothing
(element g (make display-group keep-with-next?: #t (process-children)))
(element k (make display-group keep: #t (process-children)))
(element n (make display-group (process-children)))
(element tab (make table
  (make table-column column-number: 1 width: 30mm)
  (make table-column column-number: 2 width: 40mm)
  (make table-part (process-children))))
;; a table that stays whole
(element (k tab) (make table keep: 'page
  (make table-column column-number: 1 width: 30mm)
  (make table-column column-number: 2 width: 40mm)
  (make table-part (process-children))))
(element head (make table-row label: 'header font-weight: 'bold (process-children)))
(element row (make table-row (process-children)))
(element c (make table-cell
  cell-before-row-border: #t cell-after-row-border: #t
  cell-before-column-border: #t cell-after-column-border: #t
  (make paragraph start-indent: 2pt (process-children))))
</style-specification-body>
</style-specification>
</style-sheet>
