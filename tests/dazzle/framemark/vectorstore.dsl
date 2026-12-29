<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
; A vector filled from inside procedures called for that (option -2): the
; value is made in the frame of the procedure that stores it, and the
; vector is older than that frame. The store tells the frame mark, or the
; frame's span is given back and the vector holds what the next call
; writes there.
(define (put! v i)
  (vector-set! v i (string-append "set-in-frame-" (number->string i)))
  #t)
(define (fill! v)
  (vector-fill! v (string-append "filled-in-frame-" (number->string 7)))
  #t)
(define (junk n)
  (if (= n 0)
      #t
      (let ((s (string-append "xxxxxxxxxxxxxxxxxxxxxxxx" (number->string n))))
        (junk (- n 1)))))
(define (work)
  (let ((v (make-vector 3 #f))
        (w (make-vector 2 #f)))
    (put! v 0)
    (put! v 1)
    (put! v 2)
    (fill! w)
    (junk 50)
    (string-append (vector-ref v 0) " " (vector-ref v 1) " " (vector-ref v 2)
                   " " (vector-ref w 0) " " (vector-ref w 1))))
(element doc (make simple-page-sequence (process-children)))
(element p
  (make paragraph
    (literal (work) ": ")
    (process-children)))
