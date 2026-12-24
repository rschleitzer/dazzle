<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; A stylesheet for the cookbook of The dazzle Book.

;; ---- What may be changed ------------------------------------------

(define %page-width%   148mm)
(define %page-height%  210mm)
(define %margin%       20mm)

(define %body-font%    "Times New Roman")
(define %title-font%   "Helvetica")
(define %body-size%    11pt)

(define %indent%       8mm)

;; ---- Helpers ------------------------------------------------------

(define title-style
  (style
    font-family-name: %title-font%
    font-weight: 'bold))

(define (title-of node)
  (node-list-first (select-elements (children node) "title")))

(define (plain-title node)
  (with-mode plain
    (process-node-list (title-of node))))

(mode plain
  (element title (process-children)))

;; ---- The book -----------------------------------------------------

(element cookbook
  (make simple-page-sequence
    page-width:    %page-width%
    page-height:   %page-height%
    left-margin:   %margin%
    right-margin:  %margin%
    top-margin:    (+ %margin% 2mm)
    bottom-margin: (+ %margin% 2mm)
    header-margin: (/ %margin% 2)
    footer-margin: (/ %margin% 2)
    font-family-name: %body-font%
    font-size:        %body-size%
    line-spacing:     (* 1.3 %body-size%)
    right-header: (make sequence
                    font-posture: 'italic
                    (plain-title (current-node)))
    center-footer: (page-number-sosofo)
    (process-matching-children "title")
    (make paragraph
      use: title-style
      space-before: 10mm
      space-after: 3mm
      (literal "Contents"))
    (with-mode contents
      (process-matching-children "recipe"))
    (process-matching-children "recipe")))

(element (cookbook title)
  (make paragraph
    use: title-style
    font-size: 24pt
    line-spacing: 28pt
    quadding: 'center
    space-before: 30mm
    (process-children)))

;; ---- The contents -------------------------------------------------

(mode contents
  (element recipe
    (make paragraph
      (make link
        destination: (node-list-address (current-node))
        (plain-title (current-node)))
      (make leader (literal "."))
      (current-node-page-number-sosofo))))

;; ---- A recipe -----------------------------------------------------

(element recipe
  (make display-group
    break-before: 'page
    (process-children)))

(element (recipe title)
  (make paragraph
    use: title-style
    font-size: 16pt
    line-spacing: 20pt
    space-after: 2mm
    keep-with-next?: #t
    (process-children)
    (let ((serves (attribute-string "serves" (parent))))
      (if serves
          (make sequence
            font-size: 10pt
            font-weight: 'medium
            (literal " (serves " serves ")"))
          (empty-sosofo)))))

(element intro
  (make paragraph
    font-posture: 'italic
    space-after: 3mm
    (process-children)))

(element ingredients
  (make display-group
    start-indent: %indent%
    space-after: 3mm
    (process-children)))

(define (amount-of item)
  (let ((amount (attribute-string "amount" item))
        (unit   (attribute-string "unit" item)))
    (cond ((and amount unit) (literal amount " " unit " "))
          (amount            (literal amount " "))
          (else              (empty-sosofo)))))

(element item
  (make paragraph
    (amount-of (current-node))
    (process-children)))

(element steps
  (make display-group
    start-indent: %indent%
    (process-children)))

(element step
  (make paragraph
    first-line-start-indent: (- %indent%)
    space-after: 1mm
    (make line-field
      field-width: %indent%
      (literal (number->string (child-number)) "."))
    (process-children)))

(element note
  (make paragraph
    font-size: (* 0.8 (inherited-font-size))
    line-spacing: (* 1.3 (actual-font-size))
    space-before: 3mm
    (make sequence
      font-weight: 'bold
      (literal "Note. "))
    (process-children)))

;; ---- In a line ----------------------------------------------------

(element em
  (make sequence
    font-posture: (if (equal? (inherited-font-posture) 'italic)
                      'upright
                      'italic)
    (process-children)))

(element see
  (let ((target (element-with-id (attribute-string "ref"))))
    (make link
      destination: (node-list-address target)
      (plain-title target)
      (literal " (page ")
      (with-mode page (process-node-list target))
      (literal ")"))))

(mode page
  (element recipe (current-node-page-number-sosofo)))
