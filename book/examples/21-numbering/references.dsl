<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; How deep a section lies: 1 for a section of the handbook itself.
(define (level section)
  (+ 1 (length (hierarchical-number-recursive "section" section))))

;; "2.1.3": the numbers of the sections around a section, and its own.
(define (section-number section)
  (format-number-list
    (append (hierarchical-number-recursive "section" section)
            (list (child-number section)))
    "1" "."))

(define (title-of section)
  (select-elements (children section) "title"))

;; A title as plain text, and a section as the number of its page.
(mode plain
  (element title
    (process-children)))

(mode page
  (element section
    (current-node-page-number-sosofo)))

(element handbook
  (make simple-page-sequence
    page-width: 105mm   page-height: 148mm
    left-margin: 12mm   right-margin: 12mm
    top-margin: 12mm    bottom-margin: 14mm
    font-size: 9pt      line-spacing: 12pt
    footer-margin: 7mm
    center-footer: (page-number-sosofo)
    (process-children)))

(element (handbook title)
  (make paragraph
    font-size: 18pt line-spacing: 22pt font-weight: 'bold
    (process-children)))

;; A section of the handbook itself begins a page.
(element section
  (if (= (level (current-node)) 1)
      (make display-group
        break-before: 'page
        (process-children))
      (process-children)))

(element (section title)
  (let ((level (level (parent))))
    (make paragraph
      font-weight: 'bold
      font-size: (case level ((1) 14pt) ((2) 11pt) (else 9pt))
      line-spacing: (case level ((1) 18pt) ((2) 14pt) (else 12pt))
      space-before: 10pt
      space-after: 4pt
      keep-with-next?: #t
      (literal (section-number (parent)) " ")
      (process-children))))

(element para
  (make paragraph
    space-after: 4pt
    (process-children)))

(element see
  (let ((target (element-with-id (attribute-string "section"))))
    (make link
      destination: (node-list-address target)
      (literal "section " (section-number target) " (")
      (with-mode plain
        (process-node-list (title-of target)))
      (literal ", page ")
      (with-mode page
        (process-node-list target))
      (literal ")"))))
