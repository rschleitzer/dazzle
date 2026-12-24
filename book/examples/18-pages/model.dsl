<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (page-of-pages)
  (general-indirect-sosofo
    (lambda (page pages)
      (literal (number->string page)
               " of "
               (number->string pages)))
    (page-number)
    (total-node-page-numbers (current-node))))

(define-page-model opening
  (width 105mm)
  (height 148mm)
  (region
    (x-origin 15mm) (y-origin 118mm)
    (width 78mm) (height 14mm)
    (flow heading))
  (region
    (x-origin 67mm) (y-origin 18mm)
    (width 26mm) (height 90mm)
    (flow about))
  (region
    (x-origin 15mm) (y-origin 18mm)
    (width 46mm) (height 90mm)
    (footer
      (height 6mm)
      (contents-alignment 'end)
      (generate (make paragraph
                  font-size: 7pt
                  line-spacing: 9pt
                  (page-number-sosofo)))))
  (decorate
    (decoration-area
      (make rule
        orientation: 'escapement
        length: 78mm
        line-thickness: 1pt)
      placement-point-x: 15mm
      placement-point-y: 113mm)))

(define-page-model following
  (width 105mm)
  (height 148mm)
  (region
    (x-origin 15mm) (y-origin 18mm)
    (width 78mm) (height 115mm)
    (header
      (height 8mm)
      (generate (make paragraph
                  font-size: 7pt
                  line-spacing: 9pt
                  (literal "The Harbour Almanac")
                  (make leader (literal " "))
                  (page-of-pages))))))

(element almanac
  (make page-sequence
    initial-page-models: (list opening)
    repeat-page-models: (list following)
    font-size: 9pt
    line-spacing: 12pt
    (process-children)))

(element (almanac title)
  (make paragraph
    label: 'heading
    font-size: 16pt
    line-spacing: 20pt
    font-weight: 'bold
    (process-children)))

(element (preface p)
  (make paragraph
    label: 'about
    font-size: 7pt
    line-spacing: 9pt
    space-after: 4pt
    (process-children)))

(element (chapter title)
  (make paragraph
    font-size: 11pt
    line-spacing: 14pt
    font-weight: 'bold
    space-before: 12pt
    space-after: 4pt
    keep-with-next?: #t
    (process-children)))

(element p
  (make paragraph
    space-after: 4pt
    (process-children)))

(element note
  (make paragraph
    start-indent: 5mm
    font-posture: 'italic
    space-after: 4pt
    (process-children)))
