<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define pale
  (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB")
         0.9 0.92 1))

(define (framed type sosofo)
  (make box
    display?: #t
    box-type: type
    line-thickness: 1pt
    background-color: (if (equal? type 'border) #f pale)
    space-after: 6pt
    sosofo))

(define (inside)
  (make paragraph
    start-indent: (+ (inherited-start-indent) 4pt)
    end-indent: (+ (inherited-end-indent) 4pt)
    space-before: 3pt
    space-after: 3pt
    (process-children)))

(element list
  (make simple-page-sequence
    page-width: 105mm
    page-height: 74mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    (process-children)))

(element title (framed 'border (inside)))
(element entry (framed 'background (inside)))
(element remark (framed 'both (inside)))
(element price (make sequence (literal ": ") (process-children)))
