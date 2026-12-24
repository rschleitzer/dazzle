<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (thin-rule)
  (make rule
    orientation: 'horizontal
    length: 50mm
    line-thickness: 0.5pt))

(define (card alignment content)
  (make included-container-area
    display?: #t
    width: 50mm
    height: 15mm
    contents-alignment: alignment
    content))

(element almanac
  (make simple-page-sequence
    page-width: 105mm
    page-height: 148mm
    left-margin: 15mm
    right-margin: 15mm
    top-margin: 15mm
    bottom-margin: 15mm
    font-size: 9pt
    line-spacing: 12pt
    (process-node-list
      (select-elements (descendants (current-node)) "note"))
    (thin-rule)))

(element note
  (let ((text (make paragraph
                (process-children))))
    (sosofo-append
      (thin-rule)
      (case (element-number)
        ((1) (card 'start text))
        ((2) (card 'center text))
        ((3) (card 'end text))
        ((4) (make included-container-area
               display?: #t
               width: 12mm
               height: 35mm
               contents-rotation: 90
               text))
        ((5) (make included-container-area
               display?: #t
               width: 50mm
               height: 15mm
               scale: 0.5
               text))
        (else (make included-container-area
                display?: #t
                width: 25mm
                height: 24pt
                overflow-action: 'truncate
                text))))))
