<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-characteristic page-number-once?
  "UNREGISTERED::Dazzle//Characteristic::page-number-once?" #f)

(define every #f)

(element pilot
  (make simple-page-sequence
    page-width: 90mm
    page-height: 60mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 12mm
    footer-margin: 5mm
    font-size: 9pt
    line-spacing: 11pt
    center-footer: (page-number-sosofo)
    (process-children)))

(element p
  (make paragraph
    space-after: 4pt
    (process-children)))

(element index
  (make display-group
    break-before: 'page
    (process-children)))

(element entry
  (make paragraph
    page-number-once?: (not every)
    (process-children)))

(define (page-of id)
  (with-mode page
    (process-node-list (element-with-id id))))

(element at
  (make sequence
    (literal ", ")
    (page-of (attribute-string "to"))))

(element span
  (make sequence
    (literal ", ")
    (page-of (attribute-string "from"))
    (literal "-")
    (page-of (attribute-string "to"))))

(mode page
  (element t (current-node-page-number-sosofo)))
