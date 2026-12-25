<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; The room before a block, where what stays with it goes along to the
;; next page: a block at the head of a page drops the conditional space
;; before it, and one that brought along what it stays with is not at the
;; head -- the room between the two is the room they have in the middle of
;; a page. Each sequence of pages has lines that fill its first page but
;; for one line, then: a heading that stays with its paragraph; a
;; paragraph that stays with the listing behind it, whose first line has
;; no room; a heading, its paragraph and a listing, all three; a heading
;; that stays with a block (a table, a group) and not with a line; and
;; the same heading and paragraph in the middle of a page, to measure by.
;; What stands alone at the head of a page has no room above it, as ever.
(define (pages)
  (make simple-page-sequence
    page-width: 100mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    (process-children)))
(element doc (process-children))
(element seq (pages))
(element p (make paragraph space-before: 6pt (process-children)))
(element h (make paragraph font-weight: 'bold space-before: 12pt keep-with-next?: #t (process-children)))
;; a paragraph that announces what follows
(element a (make paragraph space-before: 6pt keep-with-next?: #t (process-children)))
(element l (make paragraph font-family-name: "Courier" font-size: 9pt lines: 'asis space-before: 9pt space-after: 9pt (process-children)))
(element g (make display-group space-before: 9pt (process-children)))
(element t (make table space-before: 9pt (process-children)))
(element r (make table-row (process-children)))
(element c (make table-cell (make paragraph (process-children))))
</style-specification-body>
</style-specification>
</style-sheet>
