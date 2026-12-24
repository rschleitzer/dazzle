<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY sizes SYSTEM "sizes.scm">
]>

&sizes;

;; The space above a block, by how much it matters.
(define (space-above level)
  (* level half-line))

(define (block level)
  (make paragraph
    space-before: (space-above level)
    quadding: 'start
    (process-children)))

(element memo
  (make simple-page-sequence
    font-size: body-size
    line-spacing: (* 2 half-line)
    left-margin: 25mm
    right-margin: 25mm
    (process-children)))

(element subject
  (make paragraph
    font-size: (heading-size 1)
    font-weight: 'bold
    space-after: (space-above 2)
    (process-children)))

(element p
  (block 1))

(element b
  (make sequence
    font-weight: 'bold
    (process-children)))
