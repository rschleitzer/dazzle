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

(define (title-or-default title)
  (or title "Untitled"))

(define (safe-ratio a b)
  (and (not (= b 0))
       (/ a b)))

(root
  (try
    (and 1 2 3)
    (and 1 #f 3)
    (or #f 2 3)
    (or #f #f)
    (title-or-default "Tomato Soup")
    (title-or-default #f)
    (safe-ratio 10 4)
    (safe-ratio 10 0)
    (or (string->number "x12") 0)))
