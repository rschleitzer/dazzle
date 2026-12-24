<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element leaflet
  (make simple-page-sequence
    page-width: 148mm   page-height: 210mm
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

(element table
  (make table
    table-border: (make table-border line-thickness: 1pt)
    (make table-column
      width: 8mm
      quadding: 'end)
    (process-children)))

(element col
  (make table-column
    width: (width-of (current-node))
    quadding: (string->symbol (attribute-string "align"))))

(define (plain-cell content)
  (make table-cell
    cell-before-row-margin: 2pt
    cell-after-row-margin: 2pt
    cell-before-column-margin: 3pt
    cell-after-column-margin: 3pt
    content))

;; A row begins with a cell the document does not have: its number.
(element row
  (make table-row
    (plain-cell
      (make paragraph
        (literal (number->string (child-number)) ".")))
    (process-children)))

(element (head row)
  (make table-row
    font-weight: 'bold
    (plain-cell (empty-sosofo))
    (process-children)))

(element (foot row)
  (make table-row
    (plain-cell (empty-sosofo))
    (process-children)))

(element cell
  (let ((striped? (and (have-ancestor? "table")
                       (not (have-ancestor? "head"))
                       (even? (child-number (parent))))))
    (make table-cell
      cell-before-row-margin: 2pt
      cell-after-row-margin: 2pt
      cell-before-column-margin: 3pt
      cell-after-column-margin: 3pt
      cell-background?: striped?
      background-color: (if striped? shade #f)
      (make paragraph
        (process-children)))))
