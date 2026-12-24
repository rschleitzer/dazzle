<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")

(declare-characteristic footnote-separator-length
  "UNREGISTERED::Dazzle//Characteristic::footnote-separator-length" 144pt)
(declare-characteristic footnote-separator-thickness
  "UNREGISTERED::Dazzle//Characteristic::footnote-separator-thickness" 0.5pt)
(declare-characteristic footnote-separator-space
  "UNREGISTERED::Dazzle//Characteristic::footnote-separator-space" 10pt)

;; How long the rule above the notes is; 0pt: none.
(define rule-length 30mm)

(element voyage
  (make simple-page-sequence
    footnote-separator-length: rule-length
    footnote-separator-thickness: 2pt
    footnote-separator-space: 20pt
    page-width: 105mm
    page-height: 74mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    (process-children)))

(element title
  (make paragraph
    font-weight: 'bold
    space-after: 6pt
    (process-children)))

(element p
  (make paragraph
    space-after: 6pt
    (process-children)))

(define (number-of note)
  (number->string (element-number note)))

;; The number where the note is called, raised, and the note itself.
(element note
  (sosofo-append
    (make sequence
      font-size: 6pt
      position-point-shift: 3pt
      (literal (number-of (current-node))))
    (make page-footnote
      (process-children))))

;; A paragraph of a note; the first begins with the note's number.
(element np
  (make paragraph
    font-size: 7pt
    line-spacing: 9pt
    font-weight: 'medium
    start-indent: 0pt
    (if (= (child-number) 1)
        (literal (number-of (parent)) " ")
        (empty-sosofo))
    (process-children)))
