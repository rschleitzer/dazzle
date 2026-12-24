<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; Footnotes at the foot of the page: what a page-footnote holds -- the
;; extension class of the TeX backend, which the DocBook stylesheets make
;; where they are asked for footnotes at the bottom of the page -- stands
;; at the foot of the page it is called on, below a separator, the
;; footnotes of a page in the order they are called in. The first part of
;; the document has the separator the backend sets where nothing is said;
;; the second one says its own, and a third has none.
(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")
(declare-characteristic footnote-separator-length
  "UNREGISTERED::Dazzle//Characteristic::footnote-separator-length" 144pt)
(declare-characteristic footnote-separator-thickness
  "UNREGISTERED::Dazzle//Characteristic::footnote-separator-thickness" 0.5pt)
(declare-characteristic footnote-separator-space
  "UNREGISTERED::Dazzle//Characteristic::footnote-separator-space" 10pt)
(define (pages)
  (make simple-page-sequence
    page-width: 120mm page-height: 90mm
    left-margin: 10mm right-margin: 10mm top-margin: 12mm bottom-margin: 12mm
    header-margin: 5mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    left-header: (with-mode head (process-node-list (node-list-first (select-elements (children (current-node)) "H"))))
    center-footer: (page-number-sosofo)
    (process-children)))
(element doc (process-children))
(element part (pages))
(element (part own)
  (make simple-page-sequence
    page-width: 120mm page-height: 90mm
    left-margin: 10mm right-margin: 10mm top-margin: 12mm bottom-margin: 12mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    footnote-separator-length: 100mm footnote-separator-thickness: 1.5pt
    footnote-separator-space: 16pt
    center-footer: (page-number-sosofo)
    (process-children)))
(element (part bare)
  (make display-group
    footnote-separator-length: 0pt footnote-separator-space: 4pt
    (process-children)))
;; the heading again at the head of the page: the footnote it calls is
;; called where the heading stands, and what is made of it here -- in what
;; every page of the sequence has -- is on no page
(mode head
  (element h (make sequence font-size: 8pt (process-children)))
  (element fn (make page-footnote (process-children))))
(element h (make paragraph font-weight: 'bold font-size: 12pt line-spacing: 15pt
  space-before: 8pt space-after: 4pt keep-with-next?: #t (process-children)))
(element p (make paragraph space-before: 4pt quadding: 'justify (process-children)))
;; the footnote: its number where it is called, and what it holds at the
;; foot of the page
(define (number-of note) (number->string (element-number note)))
(element fn
  (make sequence
    (make sequence font-size: 7pt position-point-shift: 3pt (literal (number-of (current-node))))
    (make page-footnote (process-children))))
(element fp
  (make paragraph font-size: 8pt line-spacing: 9.6pt start-indent: 12pt
    first-line-start-indent: (if (= (child-number) 1) -12pt 0pt)
    space-before: 0pt quadding: 'start
    (if (= (child-number) 1)
        (make line-field field-width: 12pt (literal (number-of (parent (current-node)))))
        (empty-sosofo))
    (process-children)))
(element list (make display-group start-indent: 14pt (process-children)))
(element item (make paragraph first-line-start-indent: -10pt space-before: 2pt
  (make line-field field-width: 10pt (literal "-")) (process-children)))
(element tab (make table space-before: 6pt
  (make table-column column-number: 1 width: 40mm)
  (make table-column column-number: 2 width: 50mm)
  (make table-part (process-children))))
(element head (make table-row label: 'header font-weight: 'bold (process-children)))
(element row (make table-row (process-children)))
(element c (make table-cell cell-before-row-margin: 2pt cell-after-row-margin: 2pt
  cell-before-column-margin: 3pt cell-after-column-margin: 3pt
  cell-before-row-border: #t cell-after-row-border: #t
  cell-before-column-border: #t cell-after-column-border: #t
  (make paragraph (process-children))))
</style-specification-body>
</style-specification>
</style-sheet>
