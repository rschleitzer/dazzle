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
    ((lambda (a #!optional (b 2) #!rest more) (list a b more)) 1)
    ((lambda (a #!key (unit "pt")) (list a unit)) 3 unit: "mm")
    (let loop ((i 0) (sum 0))
      (if (> i 4) sum (loop (+ i 1) (+ sum i))))
    (letrec ((even? (lambda (n) (if (= n 0) #t (odd? (- n 1)))))
             (odd?  (lambda (n) (if (= n 0) #f (even? (- n 1))))))
      (even? 10))
    `(1 ,(+ 1 1) ,@(list 3 4))
    (case "two" (("one") 1) (("two") 2) (else 0))
    (cond ((> 1 2) 'greater) (else 'not-greater))
    (and 1 2 3)
    (or #f 2)))
