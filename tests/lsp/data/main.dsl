<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY rules SYSTEM "rules.dsl">
<!ENTITY library PUBLIC "-//Example//DOCUMENT Library//EN" CDATA DSSSL>
]>
<style-sheet>
<style-specification id="main" use="library">
<style-specification-body>

;; The size of the text of the body.
(define %body-size% 10pt)

;; Twice a length.
(define (twice length)
  (* 2 length))

(define (heading-size level)
  (let ((base (twice %body-size%)))
    (if (= level 1)
        base
        (- base 2pt))))

(root
  (make simple-page-sequence
    left-header: (literal "fixture")
    (process-children)))

(element doc
  (make paragraph
    font-size: %body-size%
    quadding: 'start
    (process-children)))

&rules;

</style-specification-body>
</style-specification>
<external-specification id="library" document="library">
</style-sheet>
