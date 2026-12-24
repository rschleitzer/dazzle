<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (text string)
  (make formatting-instruction data: string))

(define (bracketed name)
  (sosofo-append
    (text (string-append "[" name ": "))
    (process-children-trim)
    (text "]")))

;; an element by its ID
(element (sec id: two)
  (bracketed "the section two"))

;; an element by what it holds
(element (sec children: (title p p))
  (bracketed "a section of two paragraphs"))

;; an element by its place among those of its name
(element (p position: last-of-type)
  (bracketed "last p"))

(element (em only: of-type)
  (bracketed "the only em"))

;; any element, behind every other rule
(element (#t priority: -1)
  (bracketed (gi)))
