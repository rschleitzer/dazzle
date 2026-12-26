<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; What stays together: keep-with-next?, keep-with-previous? and keep: on
;; paragraphs, groups and a table, the head of a table with the first row
;; of its body. A page holds fourteen lines; every part begins a page, and
;; its lines of filling end as close to the foot as the part needs.
;; And what stays with the next before something that is parted: a row no
;; page holds (a listing with its numbers beside it, the one row of a
;; table) -- the heading goes on with its first part where the page has
;; room for nothing of it, and has at least a line of it under itself
;; where it has --, the head of a table before such a row, and a listing
;; of which four lines at least stay together at either end; and a heading
;; before a row that a page holds and the rest of this one does not, a
;; listing higher than half a page: it goes on with the row.
;; And what stays with what is before it under a paragraph: a caption has
;; the last lines of the paragraph above it, as many as widow-count keeps
;; together, and the paragraph is parted before them -- all of it goes
;; along only where it has too few lines to be parted --, and a mark a
;; point high behind the last paragraph leaves that parted where it stands.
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
;; a paragraph of lines as they are, and a mark a point high that stays
;; with what is before it
(element v (make paragraph lines: 'asis (process-children)))
(element end (make paragraph line-spacing: 1pt font-size: 1pt keep-with-previous?: #t
  (make rule orientation: 'escapement length: 0pt line-thickness: 0pt)))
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
;; a listing with the numbers of its lines: the one row of a table
(element num (make table
  (make table-column column-number: 1 width: 8mm)
  (make table-column column-number: 2 width: 62mm)
  (make table-part (make table-row (process-children)))))
(element nn (make table-cell
  (make paragraph lines: 'asis font-family-name: "Courier" font-size: 8pt quadding: 'end end-indent: 2mm (process-children))))
(element ll (make table-cell
  (make paragraph lines: 'asis font-family-name: "Courier" font-size: 8pt (process-children))))
;; a cell of paragraphs
(element cc (make table-cell
  cell-before-row-border: #t cell-after-row-border: #t
  cell-before-column-border: #t cell-after-column-border: #t
  (process-children)))
(element (cc p) (make paragraph start-indent: 2pt (process-children)))
;; a listing whose first four lines stay together, and its last four
(element lst (make paragraph lines: 'asis font-family-name: "Courier" font-size: 8pt
  orphan-count: 4 widow-count: 4 (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
