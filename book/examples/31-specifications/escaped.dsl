<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY lt  CDATA "<">
  <!ENTITY amp CDATA "&">
]>

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))

(define (smaller a b)
  (if (< a b) a b))

(element note
  (sosofo-append
    (say "1. x < y, x <= y, x<1, a & b, a &1")
    (say "2. &#60;b>bold&#60;/b>, AT&#38;T")
    (say "3. &lt;b>bold&lt;/b>, AT&amp;T")
<![CDATA[
    (say "4. <b>bold</b>, AT&T, <!-- kept -->, <?kept>")
]]>
    (say (number->string (smaller 3 4)))))
