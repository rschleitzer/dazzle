<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The workbench: (try ...) reports the value of each of its arguments.
(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))
(define (try #!rest values)
  (let loop ((rest values))
    (if (null? rest)
        (empty-sosofo)
        (let ((shown (debug (car rest))))
          (loop (cdr rest))))))

(define (text-width page-width margin)
  (- page-width (* 2 margin)))

(define (leading font-size)
  (* 1.2 font-size))

(define (in-points length)
  (string-append (number->string (/ length 1pt)) "pt"))

(define (quadding-of word)
  (case word
    (("left")   'start)
    (("right")  'end)
    (("centre") 'center)
    (else       'justify)))

(define (spell word)
  (map string (string->list word)))

(root
  (try
    (text-width 210mm 25mm)
    (/ (text-width 210mm 25mm) 1mm)
    (leading 10pt)
    (leading 11pt)
    (in-points 1in)
    (in-points 1pica)
    (quadding-of "centre")
    (quadding-of "anything")
    (spell "pan")))
