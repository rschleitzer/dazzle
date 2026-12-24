<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-characteristic page-number-format
  "UNREGISTERED::James Clark//Characteristic::page-number-format"
  "1")
(declare-characteristic page-number-restart?
  "UNREGISTERED::James Clark//Characteristic::page-number-restart?"
  #f)

(define if-first-page
  (external-procedure
    "UNREGISTERED::James Clark//Procedure::if-first-page"))
(define if-front-page
  (external-procedure
    "UNREGISTERED::James Clark//Procedure::if-front-page"))

(define (pages format content)
  (make simple-page-sequence
    page-width: 105mm
    page-height: 90mm
    left-margin: 15mm
    right-margin: 12mm
    top-margin: 20mm
    bottom-margin: 18mm
    font-size: 9pt
    line-spacing: 12pt
    page-number-format: format
    page-number-restart?: #t
    center-header: (if-first-page
                     (empty-sosofo)
                     (literal "The Harbour Almanac"))
    left-footer: (if-front-page
                   (empty-sosofo)
                   (page-number-sosofo))
    right-footer: (if-front-page
                    (page-number-sosofo)
                    (empty-sosofo))
    content))

(element almanac
  (sosofo-append
    (pages "i" (process-matching-children "title" "preface"))
    (pages "1" (process-matching-children "chapter"))))

(element (almanac title)
  (make paragraph
    font-size: 16pt
    line-spacing: 20pt
    font-weight: 'bold
    space-after: 12pt
    (process-children)))

(element (chapter title)
  (make paragraph
    font-size: 12pt
    line-spacing: 15pt
    font-weight: 'bold
    space-before: 14pt
    space-after: 4pt
    keep-with-next?: #t
    (process-children)))

(element p
  (make paragraph
    space-after: 4pt
    (process-children)))

(element note
  (make paragraph
    start-indent: 5mm
    font-posture: 'italic
    space-after: 4pt
    (process-children)))
