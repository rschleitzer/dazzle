<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; Flow object classes the PDF backend takes and makes nothing of: each
;; around one word, in a paragraph of its own.

(define (line name sosofo)
  (make paragraph
    (literal name ": before ")
    sosofo
    (literal " after")))

(element notice
  (make simple-page-sequence
    page-width: 148mm
    page-height: 105mm
    left-margin: 20mm
    top-margin: 15mm
    font-size: 10pt
    line-spacing: 14pt
    (line "box" (make box (literal "boxed")))
    (line "sideline" (make sideline (literal "marked")))
    (line "glyph-annotation" (make glyph-annotation (literal "annotated")))
    (line "emphasizing-mark" (make emphasizing-mark (literal "emphasized")))
    (line "embedded-text" (make embedded-text (literal "embedded")))
    (line "multi-mode" (make multi-mode
                         multi-modes: '(first second)
                         (literal "in modes")))
    (line "marginalia" (make marginalia (literal "in the margin")))
    (line "anchor" (make anchor (literal "anchored")))
    (line "alignment-point" (make alignment-point))))
