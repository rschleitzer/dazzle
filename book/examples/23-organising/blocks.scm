;; Blocks: the page sequence and everything displayed.

(define (line-spacing-for size)
  (* size %line-factor%))

(define heading-style
  (style
    font-weight: 'bold
    quadding: 'start))

(define ($heading$ size content)
  (make paragraph
    use: heading-style
    keep-with-next?: #t
    font-size: size
    line-spacing: (line-spacing-for size)
    space-before: size
    space-after: (/ size 2)
    content))

(define ($note-label$)
  (literal "Note: "))

(element report
  (make simple-page-sequence
    page-width: %page-width%
    page-height: %page-height%
    left-margin: %margin%
    right-margin: %margin%
    top-margin: %margin%
    bottom-margin: %margin%
    header-margin: (/ %margin% 2)
    font-size: %body-size%
    line-spacing: (line-spacing-for %body-size%)
    right-header: (if draft
                      (literal "DRAFT")
                      (empty-sosofo))
    (process-children)))

(element (report title)
  ($heading$ (* %body-size% %title-factor%)
             (process-children)))

(element (section title)
  ($heading$ %body-size%
             (sosofo-append
               (literal (section-label (parent (current-node))))
               (process-children))))

(element para
  (make paragraph
    space-after: (/ %body-size% 2)
    (process-children)))

(element note
  (make display-group
    start-indent: %note-indent%
    (process-children)))

(element (note para)
  (make paragraph
    space-after: (/ %body-size% 2)
    (if (first-sibling?)
        ($note-label$)
        (empty-sosofo))
    (process-children)))
