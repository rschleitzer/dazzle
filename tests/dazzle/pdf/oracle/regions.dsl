<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- the regions, the ports and the decoration areas of a page model
     (ISO/IEC 10179 12.6.4, 12.6.4.1, 12.5.3): a first page with a region
     for each of the ports `to` and `notes` beside the one of the principal
     port, whose header stands at the end of its height and whose footer in
     the middle of its own; decoration areas on the page and on a region,
     placed from the width and the height of what they decorate. The pages
     after it have two regions for the principal port, filled one after the
     other, and one for `notes`, which goes on there -->
(define (mark-line)
  (make rule orientation: 'escapement length: 6mm line-thickness: 0.5pt))
(define-page-model first
  (width 140mm) (height 160mm)
  (decorate (decoration-area (mark-line)
              placement-point-x: 0mm
              placement-point-y: (/ (decorated-area-height) 2)))
  (decorate (decoration-area
              (make sequence font-size: 7pt (literal "decorated"))
              placement-point-x: (- (decorated-area-width) 40mm)
              placement-point-y: (- (decorated-area-height) 10mm)))
  (region (x-origin 20mm) (y-origin 115mm) (width 55mm) (height 22mm)
          (flow to)
          (decorate (decoration-area
                      (make rule orientation: 'line-progression
                            length: 22mm line-thickness: 0.5pt)
                      placement-point-x: -2mm
                      placement-point-y: (decorated-area-height))))
  (region (x-origin 90mm) (y-origin 60mm) (width 35mm) (height 80mm)
          (flow notes))
  (region (x-origin 20mm) (y-origin 20mm) (width 65mm) (height 85mm)
          (filling-direction 'top-to-bottom) (flow #f)
          (header (height 10mm) (width 40mm) (contents-alignment 'end)
                  (generate (make paragraph font-size: 7pt line-spacing: 9pt
                              (literal "header at the end"))))
          (footer (height 10mm) (contents-alignment 'center)
                  (generate (make paragraph font-size: 7pt line-spacing: 9pt
                              quadding: 'center
                              (literal "page ") (page-number-sosofo))))))
(define-page-model next
  (width 140mm) (height 160mm)
  (decorate (decoration-area (mark-line)
              placement-point-y: (/ (decorated-area-height) 2)))
  (region (x-origin 20mm) (y-origin 90mm) (width 60mm) (height 50mm))
  (region (x-origin 20mm) (y-origin 20mm) (width 100mm) (height 60mm) (flow #f))
  (region (x-origin 90mm) (y-origin 90mm) (width 35mm) (height 50mm)
          (flow notes)))
(element doc
  (make page-sequence
    initial-page-models: (list first)
    repeat-page-models: (list next)
    font-family-name: "Times New Roman" font-size: 10pt line-spacing: 12pt
    (process-children)))
(element to (make paragraph label: 'to font-size: 9pt line-spacing: 11pt (process-children)))
(element note (make paragraph label: 'notes font-size: 8pt line-spacing: 10pt space-after: 4pt (process-children)))
(element p (make paragraph space-after: 4pt (process-children)))
