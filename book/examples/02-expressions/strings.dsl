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
    "hello"
    (string-append "type" "setting")
    (string-append "a" "b" "c")
    (string-length "hello")
    (substring "typesetting" 4 7)
    (substring "typesetting" 0 4)
    (string-length "")
    "She said \"no\"."
    (number->string 42)
    (number->string 3.5)
    (string->number "42")
    (string-append "Page " (number->string (+ 1 2)))))
