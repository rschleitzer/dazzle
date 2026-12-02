<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- included-container-area (ISO/IEC 10179 12.6.16): an area of a fixed
     size with its contents displayed in it. Displayed: contents-alignment
     start, center and end; contents higher than the area cut off
     (overflow-action: 'truncate) or going on in further areas of the same
     size ('repeat, the initial value), what is kept with the next going
     along; no height, as high as the contents; contents turned by quarter
     turns and scaled; one in another. In a line, with its position point on
     the placement path. And as what a decoration area and the header of a
     region are made of -->
(define-page-model page
  (width 160mm) (height 250mm)
  (region (x-origin 20mm) (y-origin 20mm) (width 120mm) (height 205mm)
    ; the header: an area as high as it, its contents in the middle
    (header (height 10mm)
      (generate (make included-container-area display?: #t width: 120mm height: 10mm contents-alignment: 'center
                      font-size: 7pt line-spacing: 8pt
                  (make paragraph (literal "the header of the region,"))
                  (make paragraph (literal "in the middle of its height"))))))
  ; an area 40 mm by 8 mm whose top right corner is 12 mm below the top of
  ; the page and 20 mm from its right edge: what is too much for it is cut
  (decorate (decoration-area
    (make included-container-area width: 40mm height: 8mm position-point-y: 8mm overflow-action: 'truncate
          font-size: 7pt line-spacing: 8pt quadding: 'end
      (make paragraph (literal "Page ") (page-number-sosofo))
      (make paragraph (literal "a second line"))
      (make paragraph (literal "a third that is cut off")))
    placement-point-x: (- (decorated-area-width) 60mm)
    placement-point-y: (- (decorated-area-height) 12mm)))
  ; up the left edge: 5 mm wide and 40 mm high, its bottom left corner the
  ; position point
  (decorate (decoration-area
    (make included-container-area width: 5mm height: 40mm contents-rotation: 90 font-size: 7pt line-spacing: 8pt
      (make paragraph (literal "up the left edge")))
    placement-point-x: 12mm
    placement-point-y: 60mm)))
(element doc (make page-sequence initial-page-models: (list page) repeat-page-models: (list page) font-size: 10pt line-spacing: 12pt (process-children)))
(element h (make paragraph font-weight: 'bold space-before: 8pt space-after: 2pt keep-with-next?: #t (process-children)))
(element p (make paragraph (process-children)))
(element line (make paragraph (process-children)))
(element hl (make paragraph font-posture: 'italic keep-with-next?: #t (process-children)))
(element in (make included-container-area width: 20mm height: 10mm position-point-y: 3mm contents-alignment: 'end font-size: 7pt line-spacing: 8pt
  (make paragraph (process-children)) (make paragraph (literal "below"))))
(element box
  (let ((k (attribute-string "kind")))
    (cond
      ((equal? k "start") (make included-container-area display?: #t width: 60mm height: 20mm space-after: 4pt (process-children)))
      ((equal? k "center") (make included-container-area display?: #t width: 60mm height: 20mm contents-alignment: 'center display-alignment: 'center space-after: 4pt (process-children)))
      ((equal? k "end") (make included-container-area display?: #t width: 60mm height: 20mm contents-alignment: 'end display-alignment: 'end space-after: 4pt (process-children)))
      ((equal? k "truncate") (make included-container-area display?: #t width: 60mm height: 30pt overflow-action: 'truncate (process-children)))
      ((equal? k "repeat") (make included-container-area display?: #t width: 60mm height: 24pt space-after: 6pt (process-children)))
      ((equal? k "free") (make included-container-area display?: #t width: 50mm display-alignment: 'center quadding: 'center (process-children)))
      ((equal? k "r90") (make included-container-area display?: #t width: 30mm height: 30mm contents-rotation: 90 space-after: 4pt (process-children)))
      ((equal? k "r180") (make included-container-area display?: #t width: 40mm height: 10mm contents-rotation: 180 display-alignment: 'center space-after: 4pt (process-children)))
      ((equal? k "r270") (make included-container-area display?: #t width: 30mm height: 30mm contents-rotation: 270 display-alignment: 'end space-after: 4pt (process-children)))
      ((equal? k "half") (make included-container-area display?: #t width: 40mm height: 10mm scale: 0.5 (process-children)))
      ((equal? k "wide") (make included-container-area display?: #t width: 80mm height: 10mm scale: '(2 1) (process-children)))
      ((equal? k "outer") (make included-container-area display?: #t width: 80mm height: 45mm contents-alignment: 'end (process-children)))
      ((equal? k "inner") (make included-container-area display?: #t width: 10mm height: 30mm contents-rotation: 90 display-alignment: 'end
                            font-size: 7pt line-spacing: 8pt overflow-action: 'truncate (process-children)))
      (else (process-children)))))
