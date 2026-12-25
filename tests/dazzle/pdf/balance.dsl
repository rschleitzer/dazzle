<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; Columns that are balanced, and what stays together: the height the
;; columns but the last end at is never one at which a block is parted
;; from what it stays with. Sets of two columns under their titles, each
;; said by what is in it: entries alone; a heading that stays with its
;; entry and two entries -- at half of what they need the heading stood at
;; the head of the first column and its entries in the second --; a
;; heading and one entry, which no two columns hold apart; a heading that
;; comes to the foot of the first column and goes along; a block that
;; stays whole and is higher than half of the set; a heading of four lines.
;; Then an index in the two columns of its pages, whose last page has a
;; letter and two entries left; and a page of two columns that begins with
;; three entries that stay whole.
(declare-characteristic page-n-columns
  "UNREGISTERED::James Clark//Characteristic::page-n-columns" 1)
(declare-characteristic page-column-sep
  "UNREGISTERED::James Clark//Characteristic::page-column-sep" 36pt)
(declare-characteristic page-balance-columns?
  "UNREGISTERED::James Clark//Characteristic::page-balance-columns?" #f)
(declare-characteristic column-set
  "UNREGISTERED::Dazzle//Characteristic::column-set" "")
(declare-characteristic balance-columns?
  "UNREGISTERED::Dazzle//Characteristic::balance-columns?" #f)
(define (pages columns height)
  (make simple-page-sequence
    page-width: 100mm page-height: height
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    page-n-columns: columns page-column-sep: 6mm page-balance-columns?: #t
    (process-children)))
(element doc (process-children))
(element sets (pages 1 200mm))
(element idx (pages 2 150mm))
(element t (make paragraph font-size: 8pt space-before: 8pt space-after: 2pt keep-with-next?: #t (process-children)))
(element set (make display-group column-set: "0 108 10 108" balance-columns?: #t (process-children)))
;; a letter of an index: it stays with its first entry
(element l (make paragraph font-weight: 'bold font-size: 12pt line-spacing: 14pt space-before: 4pt keep-with-next?: #t (process-children)))
(element e (make paragraph start-indent: 6pt first-line-start-indent: -6pt (process-children)))
;; what stays whole
(element w (make display-group keep: #t (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
