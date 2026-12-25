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

;; Has the engine a flow object class, under the backend of this run?
;; An engine without the procedure that says so has none of the classes
;; one would ask it about.
(define class-known?
  (or (external-procedure
        "UNREGISTERED::Dazzle//Procedure::flow-object-class?")
      (lambda (identifier) #f)))

(root
  (try
    (class-known? "ISO/IEC 10179:1996//Flow Object Class::paragraph")
    (class-known? "UNREGISTERED::Dazzle//Flow Object Class::directory")
    (class-known? "UNREGISTERED::Dazzle//Flow Object Class::file-copy")
    (class-known? "UNREGISTERED::Dazzle//Flow Object Class::hologram")))
