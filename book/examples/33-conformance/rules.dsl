<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<![CDATA[

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (text string)
  (make formatting-instruction data: string))

;; 1. A query rule: in the standard, in no mode of the engine.
(query (select-elements (descendants (current-node)) "em")
  (text "[query]"))

(element p
  (process-children-trim))

;; 2. One rule for several patterns.
(or-element (title em)
  (text "[title or em]"))

;; 3. A qualifier of a pattern beyond an attribute.
(element (p position: first-of-type)
  (sosofo-append
    (text "[first p: ")
    (process-children-trim)
    (text "]")))

;; 4. A flow object class made of others.
(declare-flow-object-macro bracketed ((open "<") #!contents content)
  (sosofo-append (text open) content (text ">")))

(element ref
  (make bracketed open: "<<"
    (text (attribute-string "to"))))

]]>
