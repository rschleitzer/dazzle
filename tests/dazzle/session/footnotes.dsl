<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; A document with footnotes at the foot of its pages for
;; tests/dazzle/session.sh, which types into it and changes it: paragraphs
;; that call footnotes, one of them a long one that is parted over two
;; pages, one of two paragraphs, a cell of a table that calls one. A
;; footnote is called by a star, not by its number: a number counts on
;; behind a footnote that comes in or goes, and what is set with what the
;; engine kept does not say it anew.
(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 100mm
    left-margin: 10mm right-margin: 10mm top-margin: 12mm bottom-margin: 14mm
    footer-margin: 6mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 13pt
    right-footer: (page-number-sosofo)
    (process-children)))
(element title
  (make paragraph font-size: 14pt line-spacing: 18pt font-weight: 'bold space-after: 6pt
    (process-children)))
(element p
  (make paragraph quadding: 'justify space-after: 5pt (process-children)))
(element em (make sequence font-posture: 'italic (process-children)))
(element fn
  (make sequence
    (literal "*")
    (make page-footnote (process-children))))
(element fp
  (make paragraph font-size: 8pt line-spacing: 10pt quadding: 'start space-after: 0pt
    start-indent: 10pt first-line-start-indent: (if (= (child-number) 1) -10pt 0pt)
    (if (= (child-number) 1)
        (make line-field field-width: 10pt (literal "*"))
        (empty-sosofo))
    (process-children)))
(element tbl
  (make table space-after: 5pt
    (make table-column width: 25mm)
    (make table-column width: 70mm)
    (make table-part (process-children))))
(element r (make table-row (process-children)))
(element c
  (make table-cell cell-before-row-margin: 1mm cell-after-row-margin: 1mm
    cell-before-column-margin: 1mm cell-after-column-margin: 1mm
    (make paragraph (process-children))))
</style-specification-body>
</style-specification>
</style-sheet>
