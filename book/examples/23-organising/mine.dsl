<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY house SYSTEM "report.dsl" CDATA DSSSL>
]>
<style-sheet>
<style-specification use="house">
<style-specification-body>

;; Reports as we want them: the house stylesheet, with changes.

;; 1. Parameters
(define %body-size% 12pt)
(define %number-sections?% #f)

;; 2. A procedure the base stylesheet calls
(define ($note-label$)
  (make sequence
    font-weight: 'bold
    (literal "Mind! ")))

;; 3. A rule replaced
(element em
  (make score
    type: 'after
    (process-children)))

;; 4. A rule with something put around it
(element note
  (sosofo-append
    (make rule
      orientation: 'horizontal
      length: 20mm
      space-after: 3pt)
    (next-match)))

</style-specification-body>
</style-specification>
<external-specification id="house" document="house" specid="print">
</style-sheet>
