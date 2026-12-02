<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; Every way text gets onto a page that the origins tell apart: the
;; document's own characters, set once where they are processed; the same
;; characters set again in a mode (the head of the pages); and text the
;; document does not have (a literal). tests/dazzle/origins.sh holds every
;; character of all.sgml to exactly one place.
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 110mm
    left-margin: 10mm right-margin: 10mm top-margin: 16mm bottom-margin: 10mm
    header-margin: 6mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 13pt
    center-header: (with-mode head
                     (process-node-list (select-elements (children (current-node)) "TITLE")))
    (process-children)))
(mode head
  (element title (make sequence font-posture: 'italic font-size: 8pt (process-children))))
(element title
  (make paragraph font-size: 14pt line-spacing: 18pt font-weight: 'bold space-after: 6pt
    (process-children)))
(element p
  (make paragraph quadding: 'justify space-after: 5pt
    break-before: (if (last-sibling?) 'page #f)
    (process-children)))
(element note
  (make paragraph space-after: 5pt start-indent: 8mm
    (make sequence font-weight: 'bold (literal "Note: "))
    (process-children)))
(element trim
  (make paragraph space-after: 5pt (process-children-trim)))
(element em (make sequence font-posture: 'italic (process-children)))
;; no flow object of its own: its text is one with the text around it
(element plain (process-children))
(element empty (make paragraph (empty-sosofo)))
(element pre
  (make paragraph font-family-name: "Courier" font-size: 9pt line-spacing: 11pt
    lines: 'asis input-whitespace-treatment: 'preserve space-after: 5pt
    (process-children)))
(element tbl
  (make table space-after: 5pt
    (make table-column width: 20mm)
    (make table-column width: 50mm)
    (make table-part (process-children))))
(element r (make table-row (process-children)))
(element c
  (make table-cell cell-before-row-margin: 1mm cell-after-row-margin: 1mm
    cell-before-column-margin: 1mm cell-after-column-margin: 1mm
    (make paragraph (process-children))))
</style-specification-body>
</style-specification>
</style-sheet>
