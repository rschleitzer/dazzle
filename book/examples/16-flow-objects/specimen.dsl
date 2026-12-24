<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define rgb
  (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB"))

(element specimen
  (make simple-page-sequence
    page-width: 148mm
    page-height: 105mm
    left-margin: 15mm
    right-margin: 15mm
    top-margin: 12mm
    bottom-margin: 12mm
    font-size: 11pt
    line-spacing: 14pt
    (process-children)))

(element title
  (sosofo-append
    (make paragraph
      font-size: 16pt
      line-spacing: 20pt
      font-weight: 'bold
      (process-children))
    (make rule
      orientation: 'horizontal
      line-thickness: 1pt
      space-before: 2pt
      space-after: 8pt)))

(element para
  (make paragraph
    space-after: 6pt
    (process-children)))

(element b
  (make sequence
    font-weight: 'bold
    (process-children)))

(element u
  (make score
    type: 'after
    (process-children)))

(element s
  (make score
    type: 'through
    (process-children)))

(element a
  (make link
    destination: (node-list-address
                   (element-with-id (attribute-string "to")))
    (make sequence
      color: (color rgb 0 0 0.7)
      (process-children))))

(element entry
  (make paragraph
    (process-children)
    (make leader (literal " ."))
    (make line-field
      field-width: 15mm
      field-align: 'end
      (literal (attribute-string "price")))))

(element warning
  (make display-group
    space-before: 8pt
    space-after: 8pt
    start-indent: 10mm
    background-color: (color rgb 0.9 0.9 0.9)
    (make paragraph
      font-weight: 'bold
      (literal "Warning"))
    (process-children)))

(element address
  (make paragraph
    space-after: 6pt
    start-indent: 10mm
    (process-children)))

(element line
  (sosofo-append
    (process-children)
    (if (last-sibling?)
        (empty-sosofo)
        (make paragraph-break))))
