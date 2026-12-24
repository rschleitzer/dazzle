<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; A paragraph with room above it.
(define (paragraph content)
  (make paragraph
    space-before: 6pt
    content))

(define tight
  (style
    font-size: 9pt
    space-before: 2pt))

(define text-size (inherited-font-size))

(root
  (make simple-page-sequence
    left-margin: 6pi
    (process-node-list (children (current-node)))))

(element memo
  (make display-group
    (process-children)))

(element p
  (paragraph (process-children)))
