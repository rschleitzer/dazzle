<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; "30mm" as a length.
(define (millimetres text)
  (* (string->number (substring text 0 (- (string-length text) 2)))
     1mm))

(element guide
  (make simple-page-sequence
    page-width: 105mm   page-height: 148mm
    left-margin: 12mm   right-margin: 12mm
    top-margin: 12mm    bottom-margin: 12mm
    font-size: 9pt      line-spacing: 12pt
    (process-children)))

(element title
  (make paragraph
    font-size: 16pt line-spacing: 20pt font-weight: 'bold
    space-after: 6pt
    (process-children)))

(element para
  (make paragraph
    space-after: 6pt
    (process-children)))

(element picture
  (let ((width (attribute-string "width")))
    (if width
        (make external-graphic
          entity-system-id: (attribute-string "file")
          display?: #t
          display-alignment: 'center
          max-width: (millimetres width)
          space-after: 6pt)
        (make external-graphic
          entity-system-id: (attribute-string "file")
          display?: #t
          display-alignment: 'center
          space-after: 6pt))))

(element mark
  (make external-graphic
    entity-system-id: (attribute-string "file")
    max-height: (* 0.7 (inherited-font-size))))
