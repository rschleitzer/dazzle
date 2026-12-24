<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")

(element voyage
  (make simple-page-sequence
    page-width: 105mm
    page-height: 74mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    header-margin: 4mm
    left-header: (with-mode head
                   (process-node-list
                     (select-elements (children (current-node)) "title")))
    (process-children)))

;; The title again at the head of every page, small, with its note.
(mode head
  (element title
    (make sequence
      font-size: 7pt
      (process-children))))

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
