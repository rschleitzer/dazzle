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

(define (opposite side)
  (case side
    ((left)  'right)
    ((right) 'left)
    (else    side)))

(root
  (try
    'italic
    (symbol? 'italic)
    (symbol? "italic")
    (equal? 'bold 'bold)
    (equal? 'bold 'Bold)
    (symbol->string 'bold)
    (string->symbol "bold")
    '(start center end)
    (opposite 'left)
    (opposite 'top)
    (if (even? 7) 'left 'right)))
