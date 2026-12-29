<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY html.dsl SYSTEM "../docbook/dsssl/html.dsl" CDATA DSSSL>
]>
<!--
    dazzle-book-html.dsl

    The stylesheet the pages of The dazzle Book are made with: the dazy
    stylesheets for DocBook, for HTML, as they lie in docbook/ (a copy),
    and below what these books want otherwise. The document is a set of
    three books; their pages lie in one directory, each named after the
    ID of its element, and the first page names the three with their
    contents.

      SP_ENCODING=utf-8 dazzle -t sgml-html -V '(define %html-dir% "site")' -d style/dazzle-book-html.dsl docbook/xml.dcl dazzle-book.xml

    (book/tools/set.sh html does that, and says where the PDFs lie.)
-->
<style-sheet>
<style-specification use="html">
<style-specification-body>

;; The pages of the three books lie in ONE directory: a chapter is the
;; address it was when the User's Guide was the only book, and an ID is
;; one in the whole set.
(define %html-book-dirs% #f)

;; ---- what dazzle-book.dsl says for the printed pages, said for these

;; What is in a document for whoever writes it is not for whoever reads
;; the book.
(define %show-comments% #f)
(define %show-annotations% #f)

;; A listing whose lines are numbered is one that a message names a line
;; of: every line has its number.
(define %linenumber-mod% 1)

;; A name of DSSSL may hold a plus sign: a line may end behind the plus
;; as behind a hyphen.
(define %name-wrap-after% "-_/:+")

;; ---- the PDFs of the books

;; Where the PDFs of the books lie, as a page says it before their
;; names: "" beside the pages, "../" one directory up, or an address
;; that ends in a slash -- a directory, never a file. #f: no page names
;; a PDF. (Given for a run: SET_PDFS of book/tools/set.sh.)
(define %book-pdfs% #f)

;; What the name of each PDF begins with, before the name of its book:
;; "dazzle-" makes dazzle-user.pdf of the book "book-user". Who hands the
;; books out under other names -- a release names its files after
;; itself -- says it here and defines nothing else again.
;; (SET_PDF_PREFIX of book/tools/set.sh.)
(define %book-pdf-prefix% "dazzle-")

;; What stands between the name of the book and ".pdf" in the name of
;; each PDF: ".de" where the books of two languages hang side by side,
;; dazzle-user.pdf and dazzle-user.de.pdf. (SET_PDF_SUFFIX of
;; book/tools/set.sh.)
(define %book-pdf-suffix% "")

;; What the line that leads to a PDF says, in the language of the
;; element it stands under -- as the words of the stylesheets are (their
;; language-of: xml:lang, or what a run names). A language that is not
;; here reads the first.
(define %book-words%
  '(("en" ("pdf" "This book as a PDF") ("pdfs" "As PDF: "))
    ("de" ("pdf" "Dieses Buch als PDF") ("pdfs" "Als PDF: "))))

(define (book-word key nd)
  (let ((own (assoc (language-of nd) %book-words%)))
    (cadr (assoc key (cdr (if own own (car %book-words%)))))))

;; The address of a book's PDF: where they lie, what their names begin
;; with, the ID of the book without its "book-", what stands behind
;; that, and ".pdf".
(define (book-pdf book)
  (let ((id (attribute-string "xml:id" book)))
    (string-append %book-pdfs% %book-pdf-prefix% (substring id 5 (string-length id)) %book-pdf-suffix% ".pdf")))

;; Under the title matter of a book the line that leads to its PDF; under
;; that of the set one that leads to all three, each by its title.
(define ($html-under-title$ nd)
  (cond ((not %book-pdfs%) (empty-sosofo))
        ((equal? (gi nd) "book")
         (hb "p" '(("class" "also"))
           (h "a" (list (list "href" (book-pdf nd))) (literal (book-word "pdf" nd)))))
        ((equal? (gi nd) "set")
         (hb "p" '(("class" "also"))
           (literal (book-word "pdfs" nd))
           (let loop ((books (select-elements (children nd) "book")) (first? #t) (out (empty-sosofo)))
             (if (node-list-empty? books)
                 out
                 (loop (node-list-rest books) #f
                       (sosofo-append out
                         (literal (if first? "" ", "))
                         (h "a" (list (list "href" (book-pdf (node-list-first books))))
                           (title-again (node-list-first books)))))))))
        (else (empty-sosofo))))

</style-specification-body>
</style-specification>
<external-specification id="html" document="html.dsl">
</style-sheet>
