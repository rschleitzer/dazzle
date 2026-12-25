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

;; A name of DSSSL may hold a plus sign, and one of them is longer than a
;; column of the tables at the back: declare-char-characteristic+property.
;; A line may end behind the plus as behind a hyphen.
(define %name-wrap-after% "-_/:+")

</style-specification-body>
</style-specification>
<external-specification id="dazy" document="dazy.dsl">
</style-sheet>
