<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- The own characters of every element of a document, in the order of its
     elements: what the origins of a page description count in (origins.mjs).
     One record for each element, a U+E000 before it: the element's name, a
     U+E001, and its character data without that of its child elements, an
     SDATA entity reference as one U+FFFC. -->
<style-sheet>
<style-specification>
<style-specification-body>
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (own-characters nl text)
  (if (node-list-empty? nl)
      text
      (let* ((n (node-list-first nl))
             (class (node-property 'class-name n default: #f)))
        (own-characters (node-list-rest nl)
          (case class
            ((data-char) (string-append text (data n)))
            ((sdata) (string-append text "\U-FFFC;"))
            (else text))))))

(default
  (make sequence
    (make formatting-instruction
      data: (string-append "\U-E000;" (gi) "\U-E001;" (own-characters (children (current-node)) "")))
    (process-node-list (select-by-class (children (current-node)) 'element))))
</style-specification-body>
</style-specification>
</style-sheet>
