<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-characteristic heading-level
  "UNREGISTERED::James Clark//Characteristic::heading-level" 0)

;; How deep a section lies: 1 for a section of the handbook itself.
(define (level section)
  (+ 1 (length (hierarchical-number-recursive "section" section))))

;; "2.1.3": the numbers of the sections around a section, and its own.
(define (section-number section)
  (let ((numbers (append (hierarchical-number-recursive "section" section)
                         (list (child-number section)))))
    (format-number-list
      numbers
      (cons "A" (map (lambda (number) "1") (cdr numbers)))
      ".")))

(define all-element-number
  (external-procedure
    "UNREGISTERED::James Clark//Procedure::all-element-number"))

;; Does a node come before another in the document?
(define (before? node other)
  (< (all-element-number node) (all-element-number other)))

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
    (process-matching-children "title")
    (make paragraph
      heading-level: 1
      font-weight: 'bold
      space-before: 12pt
      space-after: 4pt
      (literal "Contents"))
    (with-mode contents
      (process-matching-children "section"))
    (process-matching-children "section")))

(element (handbook title)
  (make paragraph
    font-size: 18pt line-spacing: 22pt font-weight: 'bold
    heading-level: 1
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
      heading-level: level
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
      (literal ")"
               (if (before? target (current-node)) " above" " below")))))

(mode contents
  (element section
    (sosofo-append
      (make paragraph
        start-indent: (* (- (level (current-node)) 1) 5mm)
        (make link
          destination: (node-list-address (current-node))
          (literal (section-number (current-node)) " ")
          (with-mode plain
            (process-node-list (title-of (current-node)))))
        (make leader
          (literal " ."))
        (current-node-page-number-sosofo))
      (if (< (level (current-node)) 2)
          (process-matching-children "section")
          (empty-sosofo)))))
