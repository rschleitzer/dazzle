<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- included-container-areas that are not set as they are made: contents
     turned by other than quarter turns, turned on their side with no
     height, contents-alignment: 'justify, and one in a line with no width -->
(define-page-model first (width 100mm) (height 100mm)
  (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 80mm)))
(element doc (make page-sequence initial-page-models: (list first) font-size: 10pt line-spacing: 12pt (process-children)))
(element to (empty-sosofo))
(element p (make sequence
  (make included-container-area display?: #t width: 40mm height: 20mm contents-rotation: 45 (make paragraph (literal "turned by 45")))
  (make included-container-area display?: #t width: 40mm contents-rotation: 90 (make paragraph (literal "on its side")))
  (make included-container-area display?: #t width: 40mm height: 20mm contents-alignment: 'justify (make paragraph (literal "justified")))
  (make paragraph (process-children) (make included-container-area height: 10mm (make paragraph (literal "no width"))))))
