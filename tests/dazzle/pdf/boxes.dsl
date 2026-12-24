<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; A box that is displayed: its border, its background, both; what it
;; holds stands in from the frame by its own indents and spaces; a box in
;; a box; one that goes on to the next page, closed at the end of each
;; page and open there; one in the cell of a table; a heading that stays
;; with the box behind it, and a box that stays whole.
(define pad 4pt)
(define (framed type)
  (make box display?: #t box-type: type
    space-before: 6pt space-after: 6pt
    line-thickness: 0.5pt
    background-color: (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB") 0.9 0.92 1)
    start-indent: (+ (inherited-start-indent) 10pt) end-indent: (+ (inherited-end-indent) 10pt)
    (process-children)))
(element doc
  (make simple-page-sequence
    page-width: 100mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    footer-margin: 4mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    center-footer: (page-number-sosofo)
    (process-children)))
(element s (make display-group break-before: 'page (process-children)))
(element h (make paragraph font-weight: 'bold keep-with-next?: #t (process-children)))
(element p (make paragraph space-before: 4pt (process-children)))
;; in a box: the text stands in from the frame, and has room above and
;; below
(element (border p) (make paragraph space-before: pad space-after: pad
  start-indent: (+ (inherited-start-indent) pad) end-indent: (+ (inherited-end-indent) pad) (process-children)))
(element (back p) (make paragraph space-before: pad space-after: pad
  start-indent: (+ (inherited-start-indent) pad) end-indent: (+ (inherited-end-indent) pad) (process-children)))
(element (both p) (make paragraph space-before: pad space-after: pad
  start-indent: (+ (inherited-start-indent) pad) end-indent: (+ (inherited-end-indent) pad) (process-children)))
(element (open p) (make paragraph space-before: pad space-after: pad
  start-indent: (+ (inherited-start-indent) pad) end-indent: (+ (inherited-end-indent) pad) (process-children)))
(element (whole p) (make paragraph space-before: pad space-after: pad
  start-indent: (+ (inherited-start-indent) pad) end-indent: (+ (inherited-end-indent) pad) (process-children)))
(element border (framed 'border))
(element back (framed 'background))
(element both (framed 'both))
;; a listing in a box: a red border of 1.5pt, dashed
(element pre
  (make box display?: #t box-type: 'both space-before: 6pt space-after: 6pt
    line-thickness: 1.5pt
    color: (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB") 0.7 0 0)
    background-color: (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB") 0.96 0.96 0.96)
    (make paragraph lines: 'asis font-family-name: "Courier" font-size: 8pt line-spacing: 10pt
      color: (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB") 0 0 0)
      space-before: 3pt space-after: 3pt start-indent: (+ (inherited-start-indent) 4pt)
      (process-children))))
;; one that goes on with its frame open where a page ends
(element open
  (make box display?: #t box-type: 'both box-open-end?: #t space-before: 6pt
    background-color: (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB") 1 0.95 0.8)
    (process-children)))
;; one that stays whole
(element whole
  (make box display?: #t keep: 'page space-before: 6pt
    (process-children)))
(element tab (make table space-before: 6pt
  (make table-column column-number: 1 width: 30mm)
  (make table-column column-number: 2 width: 45mm)
  (make table-part (process-children))))
(element row (make table-row (process-children)))
(element c (make table-cell cell-before-row-margin: 2pt cell-after-row-margin: 2pt
  cell-before-column-margin: 3pt cell-after-column-margin: 3pt
  cell-before-row-border: #t cell-after-row-border: #t
  cell-before-column-border: #t cell-after-column-border: #t
  (process-children)))
(element (c p) (make paragraph (process-children)))
(element (c both p) (make paragraph start-indent: (+ (inherited-start-indent) 2pt) (process-children)))
(element (c both) (make box display?: #t box-type: 'both line-thickness: 0.5pt
  background-color: (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB") 0.85 1 0.85)
  (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
