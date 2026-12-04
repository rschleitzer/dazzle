<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- space before a table whose first rows go to the next page: space that
     is not conditional goes there with them and stands at the top of the
     page, although it would still have fitted at the end of the page before
     (the body is 255 pt high and a line 14 pt: after fifteen lines and the
     paragraph 31 pt are left, which hold its 20 pt of space after and not a
     row of 18 pt as well); conditional space is dropped. The same before the
     header row a table begins with, and where the space does not fit. -->
(element doc
  (make simple-page-sequence
    page-width: 150mm page-height: 120mm
    left-margin: 20mm right-margin: 20mm top-margin: 15mm bottom-margin: 15mm
    font-family-name: "Times New Roman" font-size: 11pt line-spacing: 14pt
    (process-children)))
(element sect
  (if (first-sibling?)
      (make display-group (process-children))
      (make display-group break-before: 'page (process-children))))
(element p
  (make paragraph
    space-after: (display-space 20pt conditional?: (not (equal? (attribute-string "kind") "fixed")))
    (process-children)))
(element line
  (make paragraph (process-children)))
(element table
  (make table
    table-border: #t
    (make table-part (process-children))))
(element head (process-children))
(element row
  (if (equal? (gi (parent (current-node))) "head")
      (make table-row label: 'header (process-children))
      (make table-row (process-children))))
(element cell
  (make table-cell
    cell-before-row-margin: 2pt cell-after-row-margin: 2pt
    cell-before-column-margin: 3pt cell-after-column-margin: 3pt
    cell-before-row-border: #t cell-after-row-border: #t
    cell-before-column-border: #t cell-after-column-border: #t
    (make paragraph (process-children))))
