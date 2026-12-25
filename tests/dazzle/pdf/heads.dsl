<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; A heading that stays with what follows (keep-with-next?) before a group
;; set in columns (column-set:): it stays with the first lines of the
;; columns. Where they have no room under it, the heading goes to the
;; next page with them -- and so does a letter of an index that stands
;; first in the columns with its first entry, the heading above the
;; columns with both; where the first lines have room, the heading stays
;; and the columns go on on the next page; before columns that are
;; balanced; a heading of two lines; and two headings one under the
;; other.
(declare-characteristic column-set
  "UNREGISTERED::Dazzle//Characteristic::column-set" "")
(declare-characteristic balance-columns?
  "UNREGISTERED::Dazzle//Characteristic::balance-columns?" #f)
(define (attr name) (attribute-string name))
(element doc (process-children))
(element case
  (make simple-page-sequence
    page-width: 100mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    (process-children)))
(element p (make paragraph (process-children)))
(element h (make paragraph font-weight: 'bold font-size: 12pt line-spacing: 14pt
  space-before: 6pt space-after: 4pt keep-with-next?: #t (process-children)))
(element set (make display-group column-set: "0 108 10 108"
  balance-columns?: (if (attr "balance") #t #f) (process-children)))
;; a letter of an index: it stays with its first entry
(element l (make paragraph font-weight: 'bold keep-with-next?: #t (process-children)))
(element e (make paragraph start-indent: 6pt first-line-start-indent: -6pt (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
