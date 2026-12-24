<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define heading
  (style
    font-weight: 'bold
    space-before: 12pt
    keep-with-next?: #t))

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element title
  (make paragraph
    use: heading
    (process-children)))
