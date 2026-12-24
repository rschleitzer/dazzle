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
    #\a
    #\A
    #\space
    (char? #\a)
    (string-ref "hello" 1)
    (string #\o #\k)
    (string->list "abc")
    (list->string (list #\x #\y))
    (char=? #\a #\a)))
