<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The memo as a page of HTML, with a comment at its head.

(define comment-open "\U-003C;!-- ")

(define (heading text)
  (string-append "\U-003C;h1>" text "\U-003C;/h1>"))

(define comment-close " -->")

(define (comment text)
  (string-append comment-open text comment-close))

(element memo
  (make sequence
    (literal (comment "made from a memo"))
    (process-children)))

(element subject
  (literal (heading (data (current-node)))))
