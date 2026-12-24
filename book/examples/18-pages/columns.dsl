<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define-column-set-model two
  (column-subset
    (balance? #t)
    (column (x-origin 0mm) (width 56mm))
    (column (x-origin 62mm) (width 56mm))))

(element almanac
  (make simple-page-sequence
    page-width: 148mm
    page-height: 105mm
    left-margin: 15mm
    right-margin: 15mm
    top-margin: 12mm
    bottom-margin: 12mm
    font-size: 9pt
    line-spacing: 12pt
    (process-matching-children "chapter")))

(element chapter
  (sosofo-append
    (process-matching-children "title")
    (make column-set-sequence
      column-set-model: two
      (process-matching-children "p" "note"))))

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
