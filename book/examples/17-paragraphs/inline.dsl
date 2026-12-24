<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element list
  (make simple-page-sequence
    page-width: 105mm
    page-height: 100mm
    left-margin: 15mm
    right-margin: 15mm
    top-margin: 15mm
    bottom-margin: 15mm
    font-size: 10pt
    line-spacing: 14pt
    (process-children)))

(element title
  (sosofo-append
    (make paragraph
      font-size: 14pt
      line-spacing: 18pt
      font-weight: 'bold
      (process-children))
    (make rule
      orientation: 'horizontal
      line-thickness: 1pt
      space-before: 2pt
      space-after: 6pt)))

(element entry
  (make paragraph
    (make line-field
      field-width: 8mm
      field-align: 'end
      (literal (number->string (child-number)) ". "))
    (process-children)))

(element name
  (case (attribute-string "state" (parent))
    (("new")  (make score type: 'after (process-children)))
    (("gone") (make score type: 'through (process-children)))
    (else     (process-children))))

(element price
  (sosofo-append
    (make leader (literal " ."))
    (make line-field
      field-width: 14mm
      field-align: 'end
      (process-children))))

(define pale
  (color (color-space
           "ISO/IEC 10179:1996//Color-Space Family::Device RGB")
         0.9 0.9 0.8))

(element remark
  (make paragraph
    space-before: 10pt
    background-color: pale
    (process-children)))

(element sup
  (make sequence
    font-size: (* 0.7 (inherited-font-size))
    position-point-shift: 3pt
    (process-children)))

(element sub
  (make sequence
    font-size: (* 0.7 (inherited-font-size))
    position-point-shift: -2pt
    (process-children)))
