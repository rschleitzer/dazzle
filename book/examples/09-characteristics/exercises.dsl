<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define small-print
  (style
    font-size: 8pt
    line-spacing: 10pt))

(element cookbook
  (make simple-page-sequence
    font-size: 11pt
    line-spacing: 14pt
    (process-children)))

(element title (make paragraph font-weight: 'bold (process-children)))
(element intro (make paragraph (process-children)))

(element item
  (make paragraph
    use: small-print
    (process-children)))

(element step
  (make paragraph
    font-size: (* 0.9 (inherited-font-size))
    start-indent: (+ (inherited-start-indent) 5mm)
    (process-children)))

(element note
  (make paragraph
    use: small-print
    font-posture: 'italic
    (process-children)))
