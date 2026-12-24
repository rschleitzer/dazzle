<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (column heading language least)
  (make display-group
    space-after: 8pt
    (make paragraph
      font-weight: 'bold
      keep-with-next?: #t
      (literal heading))
    (make paragraph
      quadding: 'justify
      hyphenate?: (if language #t #f)
      language: language
      hyphenation-remain-char-count: least
      hyphenation-push-char-count: least
      (process-children))))

(element notice
  (make simple-page-sequence
    page-width: 60mm
    page-height: 150mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    (process-children)))

(element p
  (sosofo-append
    (column "Whole words" #f 2)
    (column "The patterns of ZZ" 'ZZ 2)
    (column "Five letters at least" 'ZZ 5)
    (column "A language without patterns" 'YY 2)))
