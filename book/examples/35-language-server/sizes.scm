;; The sizes of the memo, in one place.

(define body-size 11pt)

(define half-line 7pt)

;; The size of a heading: level 1 is the largest.
(define (heading-size level)
  (case level
    ((1) (* body-size 1.5))
    ((2) (* body-size 1.2))
    (else body-size)))
