<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; Lines kept as they are and broken where they are too long (lines:
;; 'asis-wrap): the line that goes on is indented by asis-wrap-indent:,
;; and the line that was broken has asis-wrap-char: at its end -- not
;; where it ends as the document has it ended. The same listing with
;; neither, with the indent, with the character, with both; a line of one
;; word that is parted; and a listing in the cell of a table.
(define (attr name) (attribute-string name))
(element doc
  (make simple-page-sequence
    page-width: 110mm page-height: 150mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    (process-children)))
(element h (make paragraph font-weight: 'bold space-before: 8pt space-after: 2pt keep-with-next?: #t (process-children)))
(define (listing)
  (make paragraph lines: 'asis-wrap font-family-name: "Courier" font-size: 8pt line-spacing: 10pt
    asis-wrap-indent: (if (attr "indent") 12pt 0pt)
    asis-wrap-char: (if (attr "char") #\\ #f)
    (process-children)))
(element pre (listing))
(element em (make sequence font-weight: 'bold (process-children)))
(element tab (make table
  (make table-column column-number: 1 width: 25mm)
  (make table-column column-number: 2 width: 65mm)
  (make table-part (process-children))))
(element row (make table-row (process-children)))
(element c (make table-cell cell-before-row-border: #t cell-after-row-border: #t
  cell-before-column-border: #t cell-after-column-border: #t
  cell-before-column-margin: 2pt cell-after-column-margin: 2pt
  (process-children)))
(element p (make paragraph (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
