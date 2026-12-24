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

(element table
  (make table
    (process-children)))

(element col
  (make table-column
    width: (width-of (current-node))
    quadding: (string->symbol (attribute-string "align"))))

(element row
  (make table-row
    (process-children)))

(element cell
  (make table-cell
    (make paragraph
      (process-children))))
