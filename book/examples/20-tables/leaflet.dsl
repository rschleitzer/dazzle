<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The leaflet of the kitchen garden, on small pages.

(element leaflet
  (make simple-page-sequence
    page-width: 148mm   page-height: 105mm
    left-margin: 15mm   right-margin: 15mm
    top-margin: 15mm    bottom-margin: 15mm
    font-size: 10pt     line-spacing: 13pt
    (process-children)))

(element title
  (make paragraph
    font-size: 16pt line-spacing: 20pt font-weight: 'bold
    (process-children)))

(element para
  (make paragraph
    space-before: 8pt space-after: 4pt
    (process-children)))

;; "28mm" is a length, "2*" a share of what the fixed columns leave.
(define (width-of col)
  (let* ((text (attribute-string "width" col))
         (end  (string-length text)))
    (if (equal? (substring text (- end 1) end) "*")
        (table-unit (string->number (substring text 0 (- end 1))))
        (* (string->number (substring text 0 (- end 2))) 1mm))))

(define shade
  (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB")
         0.85 0.9 0.85))

(define (number-of name node)
  (string->number (attribute-string name node)))

;; The column a cell begins in: the one the document names, or the one
;; after the cell before it, or the first.
(define (column-of cell)
  (let ((named  (attribute-string "column" cell))
        (before (ipreced cell)))
    (cond (named (string->number named))
          ((node-list-empty? before) 1)
          (else (+ (column-of before) (number-of "across" before))))))

(define thin
  (make table-border line-thickness: 0.3pt))

(element table
  (make table
    table-border: (make table-border line-thickness: 1pt)
    space-after: 4pt
    (make table-part
      (process-children))))

(element col
  (make table-column
    width: (width-of (current-node))
    quadding: (string->symbol (attribute-string "align"))))

(element row
  (make table-row
    (process-children)))

(element (head row)
  (make table-row
    label: 'header
    font-weight: 'bold
    (process-children)))

(element (foot row)
  (make table-row
    label: 'footer
    font-posture: 'italic
    (process-children)))

(element cell
  (let ((heading? (have-ancestor? "head")))
    (make table-cell
      column-number: (column-of (current-node))
      n-columns-spanned: (number-of "across" (current-node))
      n-rows-spanned: (number-of "down" (current-node))
      cell-row-alignment: 'center
      cell-before-row-margin: 2pt
      cell-after-row-margin: 2pt
      cell-before-column-margin: 3pt
      cell-after-column-margin: 3pt
      cell-before-row-border: thin
      cell-after-row-border: thin
      cell-before-column-border: thin
      cell-after-column-border: thin
      cell-background?: heading?
      background-color: (if heading? shade #f)
      (make paragraph
        (process-children)))))
