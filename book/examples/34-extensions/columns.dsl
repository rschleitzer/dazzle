<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-characteristic column-set
  "UNREGISTERED::Dazzle//Characteristic::column-set" "")

(declare-characteristic balance-columns?
  "UNREGISTERED::Dazzle//Characteristic::balance-columns?" #f)

(declare-characteristic first-page-top-margin
  "UNREGISTERED::Dazzle//Characteristic::first-page-top-margin" 0pt)

(element leaflet
  (make simple-page-sequence
    page-width: 120mm
    page-height: 60mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 10mm
    first-page-top-margin: 25mm
    font-size: 9pt
    line-spacing: 11pt
    (make paragraph
      font-weight: 'bold
      space-after: 4pt
      (literal "At the quay"))
    (make display-group
      column-set: "0 135 13.46 135"
      balance-columns?: #t
      (process-children))))

(element p
  (make paragraph
    space-after: 4pt
    (process-children)))
