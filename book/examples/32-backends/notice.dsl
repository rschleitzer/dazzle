<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

<style-sheet>
<style-specification id="print">
<style-specification-body>

(declare-characteristic heading-level
  "UNREGISTERED::James Clark//Characteristic::heading-level" 0)

(element notice
  (make simple-page-sequence
    page-width: 148mm
    page-height: 105mm
    left-margin: 20mm
    right-margin: 20mm
    top-margin: 15mm
    bottom-margin: 15mm
    font-family-name: "Times New Roman"
    font-size: 11pt
    line-spacing: 14pt
    (process-children)))

(element title
  (make paragraph
    font-size: 16pt
    line-spacing: 20pt
    font-weight: 'bold
    heading-level: 1
    space-after: 7pt
    (process-children)))

(element p
  (make paragraph
    space-after: 7pt
    quadding: 'justify
    (process-children)))

(element em
  (make sequence
    font-posture: 'italic
    (process-children)))

(element hours
  (make table
    (make table-column column-number: 1 width: 40mm)
    (make table-column column-number: 2 width: 30mm)
    (process-children)))

(element day
  (make table-row
    (process-children)))

(element name
  (make table-cell
    (make paragraph (process-children))))

(element open
  (make table-cell
    (make paragraph quadding: 'end (process-children))))

</style-specification-body>
</style-specification>

<style-specification id="online" use="print">
<style-specification-body>

(declare-characteristic scroll-title
  "UNREGISTERED::James Clark//Characteristic::scroll-title" "")

;; The notice as one scroll: this rule takes the place of the one that
;; makes pages.
(element notice
  (make scroll
    scroll-title: (data (select-elements (children (current-node)) "title"))
    font-family-name: "Times New Roman"
    font-size: 11pt
    line-spacing: 14pt
    (process-children)))

</style-specification-body>
</style-specification>
</style-sheet>
