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

;; Is a procedure of the standard built into the engine?
(define (built-in? name)
  (if (external-procedure
        (string-append "ISO/IEC 10179:1996//Procedure::" name))
      #t
      #f))

(root
  (try
    (built-in? "car")
    (built-in? "node-list-first")
    (built-in? "node-list-filter")
    (map built-in? (list "time" "sgml-parse" "general-indirect-sosofo"))
    (map built-in? (list "groveloc" "word-parse" "regexp?" "transform-grove"))
    (map built-in? (list "sync" "font-property" "footnote-number"))))
