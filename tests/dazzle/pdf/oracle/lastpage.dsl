<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- force-last-page (ISO/IEC 10179 12.6.3): a page-sequence whose last page
     is to be a back page or a front page gets a blank page more where it is
     not, with what the model of that page generates and decorates with
     and nothing of the flow: the model of blank-back-page-model or
     blank-front-page-model, or without one the model the page would have.
     Five sequences of two lines a page: three pages made four with the blank
     model; two pages left as they are; one page made two with the model of
     the sequence; a front page asked for after pages 7 and 8, a third page
     added (blank-front-page-model); and a sequence that asks for nothing.
     What is generated says the page and the pages of the document, so that
     the blank pages are counted (indirect sosofos) -->
(define (said what)
  (make paragraph font-size: 7pt line-spacing: 8pt
    (literal what)
    (literal (attribute-string "last"))
    (general-indirect-sosofo
      (lambda (x y) (literal (string-append ", page " (number->string x) " of " (number->string y))))
      (page-number) (total-node-page-numbers (ancestor "doc")))))
(define-page-model page
  (width 100mm) (height 40mm)
  (region (x-origin 10mm) (y-origin 15mm) (width 80mm) (height 17mm)
    (header (height 5mm) (generate (said "text, last page ")))))
(define-page-model blank-back
  (width 100mm) (height 40mm)
  (region (x-origin 10mm) (y-origin 15mm) (width 80mm) (height 17mm)
    (header (height 5mm) (generate (said "a blank back page, last page "))))
  (decorate (decoration-area (make rule orientation: 'escapement length: 20mm line-thickness: 1pt)
    placement-point-x: 40mm placement-point-y: 20mm)))
(define-page-model blank-front
  (width 100mm) (height 40mm)
  (region (x-origin 10mm) (y-origin 15mm) (width 80mm) (height 17mm)
    (header (height 5mm) (generate (said "a blank front page, last page ")))))
(define (last-of nd)
  (let ((a (attribute-string "last" nd)))
    (if (equal? a "either") #f (string->symbol a))))
(element doc (process-children))
(element sec
  (let ((own (equal? (attribute-string "blank") "own")))
    (make page-sequence initial-page-models: (list page) repeat-page-models: (list page)
      force-last-page: (last-of (current-node))
      blank-back-page-model: (if own blank-back #f)
      blank-front-page-model: (if own blank-front #f)
      font-size: 10pt line-spacing: 12pt (process-children))))
(element p (make paragraph (process-children)))
