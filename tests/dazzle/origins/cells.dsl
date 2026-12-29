<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- A table whose cells are made by the rule of the ROW, which processes
     what each cell element holds: the cell element is no current node.
     (The stylesheets for DocBook make their cells so.) The paragraph of a
     cell is made for the row; the origins say it is the cell's, whose
     content it takes first. -->
<style-sheet>
<style-specification>
<style-specification-body>
(define (cell c)
  (make table-cell cell-before-row-margin: 1mm cell-after-row-margin: 1mm
    cell-before-column-margin: 1mm cell-after-column-margin: 1mm
    (make paragraph (process-node-list (children c)))))
(define (cells cs)
  (if (node-list-empty? cs)
      (empty-sosofo)
      (sosofo-append (cell (node-list-first cs)) (cells (node-list-rest cs)))))
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 13pt
    (process-children)))
(element p (make paragraph space-after: 4pt (process-children)
  ;; ... and the last paragraph says the page of two such cells: the page
  ;; of an element is known by its mark, and the cell is marked where its
  ;; content takes the paragraph -- with the origins and without
  (if (and (last-sibling?) (equal? (gi (parent)) "DOC"))
      (sosofo-append (literal " Page ")
        (with-mode pg (process-node-list (element-with-id "OWN")))
        (literal " and ")
        (with-mode pg (process-node-list (element-with-id "INEL"))))
      (empty-sosofo))))
(mode pg (element c (current-node-page-number-sosofo)))
(element em (make sequence font-posture: 'italic (process-children)))
(element tbl
  (make table space-after: 5pt
    (make table-column width: 45mm)
    (make table-column width: 45mm)
    (make table-part (process-children))))
(element r (make table-row (cells (children (current-node)))))
</style-specification-body>
</style-specification>
</style-sheet>
