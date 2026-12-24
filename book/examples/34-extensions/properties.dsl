<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))

;; A property of characters of the stylesheet's own, false unless said
;; otherwise, and the characters it is true of.
(declare-char-property vowel? #f)

(add-char-properties vowel?: #t
  #\a #\e #\i #\o #\u)

(define (show #!rest values)
  (empty-sosofo))

(element leaflet
  (show (debug (char-property 'vowel? #\a))
        (debug (char-property 'vowel? #\q))
        (debug (map (lambda (c) (char-property 'vowel? c))
                    (string->list "quay")))
        (debug (char-property 'space? #\space))))
