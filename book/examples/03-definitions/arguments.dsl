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

(define (greet name #!optional (greeting "Hello"))
  (string-append greeting ", " name "!"))

(define (area #!key (width 10) (height 20))
  (* width height))

(define (count-them #!rest things)
  (length things))

(root
  (try
    (greet "Ada")
    (greet "Ada" "Good morning")
    (area)
    (area height: 2)
    (area height: 2 width: 3)
    (count-them 1 "two" 3)
    (count-them)))
