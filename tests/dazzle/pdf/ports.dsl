<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- Content that reaches the builder through a port: the head row of a
     table (label: 'header) is recorded while the rows are processed and
     played back when the table part is made. What a characteristic says
     as an OBJECT must be in the record too: the pattern of a dashed rule
     (line-dash:) and the character at the end of a broken line of a
     listing (asis-wrap-char:). The two rows make the same cell: the head
     is set as the body is. -->
<style-sheet>
<style-specification>
<style-specification-body>
(define (cell nd)
  (make table-row
    (make table-cell
      cell-before-row-margin: 1mm cell-after-row-margin: 1mm
      (make rule orientation: 'horizontal length: 30mm line-thickness: 1pt
        line-dash: (list 0pt 3pt 2pt))
      (make paragraph lines: 'asis-wrap asis-wrap-char: #\+
        font-family-name: "Courier" font-size: 10pt line-spacing: 12pt
        (process-node-list (children nd))))))
(element doc
  (make simple-page-sequence page-width: 100mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    (make table
      (make table-column width: 40mm)
      (make table-part
        (process-children)))))
(element h (make sequence label: 'header (cell (current-node))))
(element b (cell (current-node)))
</style-specification-body>
</style-specification>
</style-sheet>
