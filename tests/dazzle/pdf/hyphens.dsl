<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; Words parted by the patterns of a language (hyphenate?: with
;; language:), which the engine reads from the directory
;; DAZZLE_HYPHENATION names -- here patterns/, a handful of patterns
;; written for this text under a language that is none ('ZZ, the files
;; hyph-zz...). The same
;; paragraph in a narrow column, each time under its heading: whole words;
;; parted; at least four letters before and behind a hyphen; a language
;; without patterns; no two lines in a row that end in a hyphen; the
;; patterns of a country; ragged; and a name: a text that says behind
;; which characters a line may end in it (break-after-chars:) is parted
;; there and by no pattern -- a hyphen in it would be read as its own.
(declare-characteristic page-n-columns
  "UNREGISTERED::James Clark//Characteristic::page-n-columns" 1)
(declare-characteristic page-column-sep
  "UNREGISTERED::James Clark//Characteristic::page-column-sep" 36pt)
(declare-characteristic break-after-chars
  "UNREGISTERED::Dazzle//Characteristic::break-after-chars" "")
(define (attr name) (attribute-string name))
(element doc
  (make simple-page-sequence
    page-width: 150mm page-height: 150mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    page-n-columns: 3 page-column-sep: 8mm
    (process-children)))
(element h (make paragraph font-weight: 'bold font-size: 8pt space-before: 8pt keep-with-next?: #t (process-children)))
(element p
  (make paragraph
    quadding: (if (attr "ragged") 'start 'justify)
    hyphenate?: (if (attr "whole") #f #t)
    language: (if (attr "language") (string->symbol (attr "language")) 'ZZ)
    country: (if (attr "country") (string->symbol (attr "country")) #f)
    hyphenation-remain-char-count: (if (attr "four") 4 2)
    hyphenation-push-char-count: (if (attr "four") 4 2)
    hyphenation-ladder-count: (if (attr "ladder") 1 #f)
    (process-children)))
(element code (make sequence font-family-name: "Courier" (process-children)))
(element name (make sequence font-family-name: "Courier" break-after-chars: "_" (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
