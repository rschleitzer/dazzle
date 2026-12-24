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

(define (product numbers)
  (if (null? numbers)
      1
      (* (car numbers) (product (cdr numbers)))))

(define (longest strings)
  (apply max (map string-length strings)))

(define (keep wanted? items)
  (cond ((null? items) '())
        ((wanted? (car items))
         (cons (car items) (keep wanted? (cdr items))))
        (else (keep wanted? (cdr items)))))

(define (repeat s times)
  (if (= times 0)
      ""
      (string-append s (repeat s (- times 1)))))

(define (numbered strings)
  (let loop ((rest strings) (n 1))
    (if (null? rest)
        '()
        (cons (string-append (number->string n) ". " (car rest))
              (loop (cdr rest) (+ n 1))))))

(root
  (try
    (product '(1 2 3 4 5))
    (longest '("flour" "water" "salt"))
    (keep even? '(1 2 3 4 5 6))
    (keep (lambda (s) (> (string-length s) 4)) '("flour" "water" "salt"))
    (repeat "ab" 3)
    (numbered '("Chop" "Fry" "Serve"))))
