<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The workbench: (try ...) reports the value of each of its arguments.
(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))
(define (try #!rest values)
  (let loop ((rest values))
    (if (null? rest)
        (empty-sosofo)
        (let ((shown (debug (car rest))))
          (loop (cdr rest))))))

(root
  (try
    (color? (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB") 1 0 0))
    (color? (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device Gray") .5))
    (color? (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device CMYK") 0 0 0 1))
    (color? (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device KX") .5 0))
    (color? (color (color-space "ISO/IEC 10179:1996//Color-Space Family::CIE Based ABC"
                                white-point: (list 0.9505 1 1.089))
                   .5 .5 .5))
    (display-space? (display-space 6pt min: 4pt max: 9pt))
    (inline-space? (inline-space 2pt))
    (address? (idref-address "one"))
    (glyph-id? (glyph-id "ISO/IEC 10036/RA//Glyphs::1"))
    (char-property 'script #\a)
    (style? (merge-style (style font-size: 12pt) (style font-weight: 'bold)))
    (sosofo? (sosofo-label (literal "a") 'aside))))
