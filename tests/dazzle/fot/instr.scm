; instr.scm - formatting-instruction under a backend that formats.
;
; ASCII ONLY and no angle brackets in comments (the .scm is parsed as SGML).
;
; The class is bound under every backend. What it writes is each backend's
; own: the TeX backend puts the text into its output as it is, the HTML
; backend too (html/hs4), and the others -- fot, rtf, mif -- make nothing of
; it. The goldens are the reference's.
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(element doc
  (make simple-page-sequence
    (process-children)))
(element title
  (make paragraph
    font-size: 18pt
    (make formatting-instruction data: "\\Before{}")
    (process-children)
    (make formatting-instruction data: "\\Behind{}")))
(element p
  (make paragraph
    (process-children)))
(element em
  (make sequence
    font-posture: 'italic
    (make formatting-instruction data: "{\\em ")
    (process-children)
    (make formatting-instruction data: "}")))
