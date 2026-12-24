<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; Page numbers and columns: the pages before the text numbered i, ii; the
;; first chapter begins the numbers anew, and the second goes on behind
;; it; an index in two columns that are balanced (page-n-columns), each
;; entry saying a page once though two of its terms stand on it, and a
;; range that begins and ends on one page as that page; a list in three
;; columns under a heading that goes across them (column-set); a footnote
;; in the columns, across the page.
(declare-characteristic page-number-format
  "UNREGISTERED::James Clark//Characteristic::page-number-format" "1")
(declare-characteristic page-number-restart?
  "UNREGISTERED::James Clark//Characteristic::page-number-restart?" #f)
(declare-characteristic page-n-columns
  "UNREGISTERED::James Clark//Characteristic::page-n-columns" 1)
(declare-characteristic page-column-sep
  "UNREGISTERED::James Clark//Characteristic::page-column-sep" 36pt)
(declare-characteristic page-balance-columns?
  "UNREGISTERED::James Clark//Characteristic::page-balance-columns?" #f)
(declare-characteristic page-number-once?
  "UNREGISTERED::Dazzle//Characteristic::page-number-once?" #f)
(declare-characteristic column-set
  "UNREGISTERED::Dazzle//Characteristic::column-set" "")
(declare-characteristic balance-columns?
  "UNREGISTERED::Dazzle//Characteristic::balance-columns?" #f)
(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")
(define (pages format restart? columns)
  (make simple-page-sequence
    page-width: 100mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    footer-margin: 4mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    page-number-format: format
    page-number-restart?: restart?
    page-n-columns: columns page-column-sep: 6mm page-balance-columns?: #t
    center-footer: (page-number-sosofo)
    (process-children)))
(element doc (process-children))
(element front (pages "i" #f 1))
(element ch (pages "1" (= (child-number) 1) 1))
(element idx (pages "1" #f 2))
(element h (make paragraph font-weight: 'bold space-after: 4pt keep-with-next?: #t (process-children)))
(element p (make paragraph space-after: 4pt (process-children)))
(element t (empty-sosofo))
(element fn (make sequence (literal "*") (make page-footnote (make paragraph font-size: 8pt line-spacing: 10pt (literal "* ") (process-children)))))
;; the contents: the page each chapter begins on
(element toc (make paragraph space-after: 4pt
  (literal "The chapters begin on pages ")
  (with-mode page (process-node-list (select-elements (children (parent (parent (current-node)))) "CH")))))
(mode page
  (element ch (make sequence (if (= (child-number) 1) (empty-sosofo) (literal " and ")) (current-node-page-number-sosofo)))
  (element t (current-node-page-number-sosofo)))
;; an entry of the index: its word, and behind it the pages of its terms
(element e (make paragraph page-number-once?: #t start-indent: 6pt first-line-start-indent: -6pt (process-children)))
(element r (make sequence (literal ", ")
  (with-mode page (process-node-list (element-with-id (attribute-string "TO"))))))
(element rr (make sequence (literal ", ")
  (with-mode page (process-node-list (element-with-id (attribute-string "FROM"))))
  (literal "\U-2013;")
  (with-mode page (process-node-list (element-with-id (attribute-string "TO"))))))
;; a list in three columns under its heading
(element list (make display-group column-set: "0 70 5 70 5 70" balance-columns?: #t space-after: 6pt (process-children)))
(element li (make paragraph (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
