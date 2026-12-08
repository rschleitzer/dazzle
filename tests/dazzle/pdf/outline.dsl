<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; The outline: every paragraph with a heading-level above 0 is an entry
;; that goes to its first line. All headings here say level 1, as the
;; DocBook stylesheets say for a book's title, its parts and its chapters;
;; the entries nest as the elements do: a chapter's under its part's, a
;; section's under its chapter's. The book's title and its contents are
;; both made under the book: the contents goes under the title, before the
;; parts. A part's title is made in a mode, under the part. A title with
;; no text is no entry; white space in a title is one space.
(declare-characteristic heading-level
  "UNREGISTERED::James Clark//Characteristic::heading-level" 0)
(define (heading) (make paragraph heading-level: 1 font-weight: 'bold (process-children)))
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 12pt line-spacing: 16pt
    (process-children)))
(element (doc title)
  (sosofo-append
    (heading)
    (make paragraph heading-level: 1 break-before: 'page (literal "Contents"))))
(element part
  (make display-group break-before: 'page
    (with-mode part-title (process-node-list (select-elements (children (current-node)) "title")))
    (process-node-list (select-elements (children (current-node)) "chap"))))
(mode part-title (element title (heading)))
(element (part title) (empty-sosofo))
(element chap (make display-group break-before: 'page (process-children)))
(element (chap title) (heading))
(element (sect title) (heading))
(element p (make paragraph (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
