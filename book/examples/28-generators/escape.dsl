<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

;; ---- Text for the target ---------------------------------------------

;; A text with some of its characters replaced: the table is a list
;; of pairs of a character and the string that takes its place.
(define (replaced text table)
  (apply string-append
         (map (lambda (c)
                (let ((entry (assoc c table)))
                  (if entry (cdr entry) (string c))))
              (string->list text))))

;; "..." as C, TypeScript and many others read it.
(define (c-string text)
  (string-append
    "\""
    (replaced text (list (cons #\\ "\\\\")
                         (cons #\" "\\\"")))
    "\""))

;; '...' as SQL reads it.
(define (sql-string text)
  (string-append
    "'"
    (replaced text (list (cons #\' "''")))
    "'"))

;; A value of an XML attribute, safe also where the backend is not.
(define (xml-value text)
  (replaced text (list (cons #\&#38; "&#38;amp;")
                       (cons #\&#60; "&#38;lt;")
                       (cons #\" "&#38;quot;"))))

;; Runs of spaces, tabs and line ends become one space; none at the ends.
(define (blank? c)
  (member c (list #\space #\U-0009 #\U-000D #\U-000A)))

(define (normalized text)
  (let loop ((rest (string->list text)) (out '()) (gap #f))
    (cond ((null? rest) (list->string (reverse out)))
          ((blank? (car rest)) (loop (cdr rest) out (not (null? out))))
          (else (loop (cdr rest)
                      (cons (car rest) (if gap (cons #\space out) out))
                      #f)))))

(element schema
  (sosofo-append
    (line (c-string "open"))
    (line (c-string "Dear \"valued\" customer"))
    (line (c-string "C:\\shop"))
    (line (sql-string "open"))
    (line (sql-string "it's paid"))
    (line (xml-value "a &#60; b &#38; \"c\""))
    (line "[" (normalized "   Handed   to
        the carrier.  ") "]")))
