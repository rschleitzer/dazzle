<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- included-container-areas whose content is higher than they are, with
     overflow-action: 'error: one displayed, one in a decoration area. The
     same with 'truncate is cut off and nothing is said -->
(define (three)
  (make sequence
    (make paragraph (literal "one"))
    (make paragraph (literal "two"))
    (make paragraph (literal "three"))))
(define-page-model first (width 100mm) (height 100mm)
  (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 60mm))
  (decorate (decoration-area
    (make included-container-area width: 30mm height: 5mm overflow-action: 'error font-size: 8pt line-spacing: 10pt (three))
    placement-point-x: 10mm placement-point-y: 80mm))
  (decorate (decoration-area
    (make included-container-area width: 30mm height: 5mm overflow-action: 'truncate font-size: 8pt line-spacing: 10pt (three))
    placement-point-x: 50mm placement-point-y: 80mm)))
(element doc (make page-sequence initial-page-models: (list first) font-size: 10pt line-spacing: 12pt (process-children)))
(element to (empty-sosofo))
(element p (make sequence
  (make paragraph (process-children))
  (make included-container-area display?: #t width: 40mm height: 20pt overflow-action: 'error (three))
  (make included-container-area display?: #t width: 40mm height: 20pt overflow-action: 'truncate (three))))
