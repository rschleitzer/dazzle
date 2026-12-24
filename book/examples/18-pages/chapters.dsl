<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-characteristic page-number-format
  "UNREGISTERED::James Clark//Characteristic::page-number-format"
  "1")
(declare-characteristic page-number-restart?
  "UNREGISTERED::James Clark//Characteristic::page-number-restart?"
  #f)

(define (pages format restart? content)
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
    page-number-restart?: restart?
    center-footer: (page-number-sosofo)
    content))

(element almanac
  (sosofo-append
    (pages "i" #f (process-matching-children "title" "preface"))
    (process-matching-children "chapter")))

(element chapter
  (pages "1" (= (child-number) 1) (process-children)))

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
