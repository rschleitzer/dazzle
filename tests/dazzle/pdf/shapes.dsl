<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; An external graphic that is SVG with what a drawing made elsewhere has
;; (emblem.svg): a viewBox that begins off the origin, its size in mm, groups
;; that hand down what their shapes are painted with -- as attributes and in
;; a style -- and their transforms (translate, rotate, scale, matrix, skewX),
;; a rectangle with rounded corners, an ellipse, a polyline, a polygon, and
;; paths with every command of their data: lines, cubic and quadratic curves
;; and their smooth ones, arcs, and a hole by the even-odd rule. What is in
;; defs, and a group that is not displayed, is not drawn. Set displayed at
;; its own size, in a line, and in an included-container-area whose contents
;; are turned -- there narrower than it is high: fitted in, in the middle.
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 110mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Tiny" font-size: 10pt line-spacing: 14pt
    (process-children)))
(element p (make paragraph space-before: 2mm (process-children)))
(element fig
  (make external-graphic
    display?: #t
    display-alignment: 'center
    entity-system-id: "emblem.svg"))
(element mark
  (make external-graphic
    entity-system-id: "emblem.svg"
    max-height: 8mm
    scale: 'max-uniform))
(element box
  (make included-container-area
    display?: #t
    width: 30mm height: 24mm
    contents-rotation: 90
    (make external-graphic
      display?: #t
      entity-system-id: "emblem.svg"
      max-width: 22mm max-height: 28mm
      scale: 'max)))
</style-specification-body>
</style-specification>
</style-sheet>
