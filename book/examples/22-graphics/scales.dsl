<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (shown caption graphic)
  (sosofo-append
    (make paragraph
      space-before: 6pt
      (literal caption))
    graphic))

(element guide
  (make simple-page-sequence
    page-width: 105mm   page-height: 148mm
    left-margin: 12mm   right-margin: 12mm
    top-margin: 12mm    bottom-margin: 12mm
    font-size: 9pt      line-spacing: 12pt
    (shown "As it is"
           (make external-graphic
             entity-system-id: "waymark.png"
             display?: #t))
    (shown "scale: 2"
           (make external-graphic
             entity-system-id: "waymark.png"
             display?: #t
             scale: 2))
    (shown "scale: '(3 0.5)"
           (make external-graphic
             entity-system-id: "waymark.png"
             display?: #t
             scale: '(3 0.5)))
    (shown "max-width: 20mm"
           (make external-graphic
             entity-system-id: "waymark.png"
             display?: #t
             max-width: 20mm))
    (shown "max-height: 4mm"
           (make external-graphic
             entity-system-id: "waymark.png"
             display?: #t
             max-height: 4mm))
    (shown "max-width: 20mm max-height: 4mm"
           (make external-graphic
             entity-system-id: "waymark.png"
             display?: #t
             max-width: 20mm
             max-height: 4mm))
    (shown "scale: 'max max-width: 20mm max-height: 4mm"
           (make external-graphic
             entity-system-id: "waymark.png"
             display?: #t
             scale: 'max
             max-width: 20mm
             max-height: 4mm))))
