<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY house SYSTEM "report.dsl" CDATA DSSSL>
]>
<style-sheet>
<style-specification use="house">
<style-specification-body>

(define %margin% 10mm)
(define %note-indent% 0mm)

(define ($note-label$)
  (empty-sosofo))

(element note
  (make display-group
    font-posture: 'italic
    (next-match)))

(element (note para em)
  (make sequence
    font-posture: 'upright
    (process-children)))

</style-specification-body>
</style-specification>
<external-specification id="house" document="house" specid="print">
</style-sheet>
