<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define body-size 11pt)

(define small-size 9pt)

(define (block level)
  (make paragraph
    space-before: (* level half-line)
    quading: 'start
    (process-children)))

(define (twice size)
  (define factor 2)
  (* size factor))

(element memo
  (make simple-page-sequence
    font-size: body-size
    (process-children)))

(element subject
  (make paragraf
    font-weight: 'fat
    (process-children)))

(element p
  (block))

(element note
  (with-mode margin
    (process-children)))

(element b
  (make rule
    (literal "bold")))

(define body-size 12pt)
