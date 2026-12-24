<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- The memo, a second try. -->

;; Paragraphs come out as <p> ... </p>; the subject is skipped.

(define (earlier? a b)
  (string<? a b))

(define label "Für Freitag: ")

(element p
  (make sequence
    (literal label)
    (process-children)))
