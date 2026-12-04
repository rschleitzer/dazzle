<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- indirect sosofos (ISO/IEC 10179 12.5.1) in what a page model generates
     and decorates with: a header that says "page x of y", x the page within
     the sequence and y the pages of the whole document, made by a procedure
     of the two numbers (general-indirect-sosofo) that says more on the last
     page; a decoration area whose mark is as many rules as the page number
     says, and none on an even page; the number alone in roman numerals,
     three added, and one that is set on every second page only
     (number-indirect-sosofo); the same in the footer of a simple page
     sequence, whose pages go on counting -->
(define (marks n)
  (if (= n 0)
      (empty-sosofo)
      (sosofo-append
        (make rule orientation: 'line-progression length: 3mm line-thickness: 1pt)
        (literal " ")
        (marks (- n 1)))))
(define (whole) (total-node-page-numbers (ancestor "doc")))
(define-page-model page
  (width 100mm) (height 40mm)
  (region (x-origin 10mm) (y-origin 15mm) (width 80mm) (height 17mm)
    (header (height 5mm)
      (generate (make paragraph font-size: 7pt line-spacing: 8pt
        (literal (attribute-string "title"))
        (literal ": ")
        (general-indirect-sosofo
          (lambda (x y)
            (sosofo-append
              (literal (string-append "page " (number->string x) " of " (number->string y)))
              (if (= x 2) (literal ", the second of its section") (empty-sosofo))))
          (page-number) (whole))
        (literal " [")
        (number-indirect-sosofo (page-number) format: "i" add: 3)
        (literal "] [")
        (number-indirect-sosofo (page-number) multiple: 2)
        (literal "]")))))
  (decorate (decoration-area
    (make included-container-area width: 40mm height: 4mm position-point-y: 4mm font-size: 7pt line-spacing: 8pt
      (make paragraph
        (general-indirect-sosofo
          (lambda (x) (if (odd? x) (marks x) (empty-sosofo)))
          (page-number))))
    placement-point-x: 10mm
    placement-point-y: (- (decorated-area-height) 2mm))))
(element doc (process-children))
(element sec (make page-sequence initial-page-models: (list page) repeat-page-models: (list page) font-size: 10pt line-spacing: 12pt (process-children)))
(element app
  (make simple-page-sequence
    page-width: 100mm page-height: 40mm
    left-margin: 10mm right-margin: 10mm top-margin: 8mm bottom-margin: 15mm
    font-size: 10pt line-spacing: 12pt
    center-footer: (make sequence font-size: 7pt
      (general-indirect-sosofo
        (lambda (x y) (literal (string-append (number->string x) "/" (number->string y))))
        (page-number) (whole)))
    (process-children)))
(element p (make paragraph (process-children)))
