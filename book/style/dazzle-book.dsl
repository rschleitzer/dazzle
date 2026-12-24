<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY dazy.dsl SYSTEM "../docbook/dsssl/dazy.dsl" CDATA DSSSL>
]>
<!--
    dazzle-book.dsl

    The stylesheet The dazzle Book is set with: the dazy stylesheets for
    DocBook as they lie in docbook/ (a copy; docbook/dazy.outfit says of
    what), and below what this book wants otherwise.

      SP_ENCODING=utf-8 dazzle -t pdf -o dazzle-book.pdf -d style/dazzle-book.dsl docbook/xml.dcl dazzle-book.xml
-->
<style-sheet>
<style-specification use="dazy">
<style-specification-body>

;; The contents name the chapters and their sections, not the sections of
;; sections: the book has some four hundred of them.
(define %toc-section-depth% 1)

;; What is in a document for whoever writes it is not for whoever reads
;; the book.
(define %show-comments% #f)
(define %show-annotations% #f)

;; A listing whose lines are numbered is one that a message names a line
;; of: every line has its number.
(define %linenumber-mod% 1)

;; A listing of up to twelve lines stays on one page. The stylesheets
;; keep one of up to thirty whole; this book has a listing or two on
;; nearly every page, many of them a third of a page long, and with
;; thirty one page in five ended a third empty or more.
(define %verbatim-keep-lines% 12)

</style-specification-body>
</style-specification>
<external-specification id="dazy" document="dazy.dsl">
</style-sheet>
