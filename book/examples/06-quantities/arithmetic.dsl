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

(root
  (try
    (+ 1in 12pt)
    (- 1in 12pt)
    (* 2 12pt)
    (/ 1in 2)
    (* 1.5 10pt)
    (- 210mm 50mm)
    (max 10pt 1pica)
    (< 1cm 1in)
    (= 1in 72pt)
    (/ 1in 1pt)
    (/ 210mm 1in)
    (/ (- 210mm 50mm) 1mm)
    (* 2cm 3cm)))
