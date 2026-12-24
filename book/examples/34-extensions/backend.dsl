<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; Characteristics and classes that individual backends add.

(declare-characteristic page-n-columns
  "UNREGISTERED::James Clark//Characteristic::page-n-columns" 1)

(declare-characteristic page-column-sep
  "UNREGISTERED::James Clark//Characteristic::page-column-sep" .5in)

(declare-characteristic page-balance-columns?
  "UNREGISTERED::James Clark//Characteristic::page-balance-columns?" #f)

(declare-characteristic page-two-side?
  "UNREGISTERED::OpenJade//Characteristic::page-two-side?" #f)

(declare-characteristic two-side-start-on-right?
  "UNREGISTERED::OpenJade//Characteristic::two-side-start-on-right?" #f)

(declare-characteristic heading-level
  "UNREGISTERED::James Clark//Characteristic::heading-level" 0)

(declare-flow-object-class page-float
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-float")

(declare-flow-object-class index-entry
  "UNREGISTERED::ISOGEN//Flow Object Class::index-entry")

(element leaflet
  (make simple-page-sequence
    page-width: 120mm
    page-height: 60mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    page-n-columns: 2
    page-column-sep: 5mm
    page-balance-columns?: #t
    page-two-side?: #t
    two-side-start-on-right?: #t
    (make paragraph
      heading-level: 1
      font-weight: 'bold
      (literal "At the quay"))
    (process-children)))

(element p
  (case (child-number)
    ((2) (make paragraph
           (make index-entry
             components: (list "boats" "leaving")
             (empty-sosofo))
           (process-children)))
    ((3) (make page-float
           (make paragraph
             (process-children))))
    (else (make paragraph
            (process-children)))))
