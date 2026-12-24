<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- Every way a rule comes to set a part of a page, once: the origins say
     which rule it was (tests/dazzle/origins.mjs holds each of them).
     The rules are found there by their first lines: one rule a line. -->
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
(root (process-children))
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 120mm
    left-margin: 10mm right-margin: 10mm top-margin: 16mm bottom-margin: 10mm
    header-margin: 6mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 13pt
    center-header: (with-mode head
                     (process-node-list (select-elements (children (current-node)) "TITLE")))
    (process-children)))
(mode head
  (element title (make sequence font-size: 8pt (process-children))))
(element title (make paragraph font-size: 14pt line-spacing: 18pt space-after: 6pt (process-children)))
(id "first" (make paragraph font-posture: 'italic space-after: 5pt (process-children)))
(element sec (process-children))
(element (sec p) (next-match))
(element p (make paragraph space-after: 5pt (process-children)))
(element em (make sequence font-posture: 'italic (process-children)))
(element list (process-children))
(element item
  (sosofo-append
    (make paragraph space-after: 5pt
      (literal "- ")
      (with-mode first (process-node-list (node-list-first (children (current-node))))))
    (process-node-list (node-list-rest (children (current-node))))))
(mode first
  (default (process-children)))
(element tbl
  (make table space-after: 5pt
    (make table-column width: 45mm)
    (make table-column width: 45mm)
    (make table-part (process-children))))
(element r (make table-row (cells (children (current-node)))))
</style-specification-body>
</style-specification>
</style-sheet>
