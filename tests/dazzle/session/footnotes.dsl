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
;;
;; What stays together and what is framed is in it too, so that a key
;; finds it where it was: the title stays with the paragraph behind it, a
;; paragraph with an emphasis in it stands in a box with a border and a
;; background, which a page may end in, one that calls no footnote stays
;; whole, and the table stays whole in a box of its own. (By what a
;; paragraph holds, not by its number among the paragraphs: that counts
;; on like the number of a footnote.)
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
    keep-with-next?: #t
    (process-children)))
(define (framed content)
  (make box display?: #t box-type: 'both line-thickness: 0.5pt
    background-color: (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB") 0.93 0.93 0.93)
    space-after: 5pt
    content))
(define (has? name)
  (not (node-list-empty? (select-elements (children (current-node)) name))))
(element p
  (if (has? "em")
      (framed (make paragraph quadding: 'justify start-indent: 4pt end-indent: 4pt
                space-before: 3pt space-after: 3pt (process-children)))
      (make paragraph quadding: 'justify space-after: 5pt
        keep: (if (has? "fn") #f 'page)
        (process-children))))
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
  (make box display?: #t box-type: 'border line-thickness: 0.5pt space-after: 5pt keep: 'page
    (make table
      (make table-column width: 25mm)
      (make table-column width: 70mm)
      (make table-part (process-children)))))
(element r (make table-row (process-children)))
(element c
  (make table-cell cell-before-row-margin: 1mm cell-after-row-margin: 1mm
    cell-before-column-margin: 1mm cell-after-column-margin: 1mm
    (make paragraph (process-children))))
</style-specification-body>
</style-specification>
</style-sheet>
