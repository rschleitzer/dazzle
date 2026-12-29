; hs4.scm - formatting-instruction under the HTML backend: its text is put
; into the page as markup, where it stands. (ASCII only, no angle brackets in
; a comment: the file is parsed as SGML. The markup is written with
; character references for that reason.)
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(element doc
  (make scroll
    (process-children)))
(element title
  (make paragraph
    font-size: 18pt
    (make formatting-instruction data: "&#60;hr&#62;")
    (process-children)))
(element p
  (make paragraph
    (process-children)
    (make formatting-instruction data: "&#60;!-- behind a paragraph --&#62;")))
(element em
  (make sequence
    font-posture: 'italic
    (process-children)))
