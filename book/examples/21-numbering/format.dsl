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
    (format-number 4 "1")
    (format-number 4 "01")
    (format-number 4 "001")
    (format-number 123 "01")
    (format-number 4 "a")
    (format-number 4 "A")
    (format-number 27 "a")
    (format-number 4 "i")
    (format-number 4 "I")
    (format-number 1999 "I")
    (format-number 0 "1")
    (format-number 0 "a")
    (format-number 0 "i")
    (format-number-list '(2 1 3) "1" ".")
    (format-number-list '(2 1 3) '("A" "1" "a") ".")
    (format-number-list '(2 1 3) '("I" "1" "a") '("-" ")"))
    (format-number-list '() "1" ".")
    (format-number-list '(7) "1" ".")))
