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

(define unit-names
  '(("g"  "gram")
    ("kg" "kilogram")
    ("ml" "millilitre")))

(define (unit-name abbreviation)
  (let ((entry (assoc abbreviation unit-names)))
    (if entry
        (car (cdr entry))
        abbreviation)))

(root
  (try
    (assoc "kg" unit-names)
    (assoc "cup" unit-names)
    (unit-name "kg")
    (unit-name "cup")
    (map unit-name '("g" "ml" "pinch"))))
