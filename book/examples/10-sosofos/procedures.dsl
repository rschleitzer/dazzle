<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (labelled label content)
  (make paragraph
    (make sequence
      font-weight: 'bold
      (literal label))
    content))

(define (heading size content)
  (make paragraph
    font-size: size
    line-spacing: (* 1.2 size)
    font-weight: 'bold
    space-before: (* 0.5 size)
    content))

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element title          (heading 20pt (process-children)))
(element (recipe title) (heading 14pt (process-children)))

(element intro (labelled "About: " (process-children)))
(element note  (labelled "Note: "  (process-children)))

(element item  (make paragraph (process-children)))
(element step  (make paragraph (process-children)))
