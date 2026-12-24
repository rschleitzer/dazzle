<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

<!-- What every generator needs, whatever its model and its target. -->

<style-sheet>
<style-specification id="language">
<style-specification-body>

;; ---- The language: which letter is the capital of which -------------

(define-language latin
  (toupper (#\a #\A) (#\b #\B) (#\c #\C) (#\d #\D) (#\e #\E) (#\f #\F)
           (#\g #\G) (#\h #\H) (#\i #\I) (#\j #\J) (#\k #\K) (#\l #\L)
           (#\m #\M) (#\n #\N) (#\o #\O) (#\p #\P) (#\q #\Q) (#\r #\R)
           (#\s #\S) (#\t #\T) (#\u #\U) (#\v #\V) (#\w #\W) (#\x #\X)
           (#\y #\Y) (#\z #\Z))
  (tolower (#\A #\a) (#\B #\b) (#\C #\c) (#\D #\d) (#\E #\e) (#\F #\f)
           (#\G #\g) (#\H #\h) (#\I #\i) (#\J #\j) (#\K #\k) (#\L #\l)
           (#\M #\m) (#\N #\n) (#\O #\o) (#\P #\p) (#\Q #\q) (#\R #\r)
           (#\S #\s) (#\T #\t) (#\U #\u) (#\V #\v) (#\W #\w) (#\X #\x)
           (#\Y #\y) (#\Z #\z)))

(declare-default-language latin)

</style-specification-body>
</style-specification>

<style-specification id="text" use="language">
<style-specification-body>

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

;; ---- Lines -----------------------------------------------------------

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (indent depth)
  (if (= depth 0)
      ""
      (string-append "  " (indent (- depth 1)))))

;; The first line of every generated file: a comment of the target.
(define (notice comment name)
  (line comment " Generated from the schema " name ". Do not edit."))

;; ---- Names ----------------------------------------------------------

(define (join strings separator)
  (cond ((null? strings) "")
        ((null? (cdr strings)) (car strings))
        (else (string-append (car strings)
                             separator
                             (join (cdr strings) separator)))))

;; The words of a name of the model: "unit_price" gives ("unit" "price").
(define (words name)
  (let loop ((rest (string->list name)) (word '()) (done '()))
    (let ((closed (if (null? word)
                      done
                      (cons (list->string (reverse word)) done))))
      (cond ((null? rest) (reverse closed))
            ((equal? (car rest) #\_) (loop (cdr rest) '() closed))
            (else (loop (cdr rest) (cons (car rest) word) done))))))

(define (upper string)
  (list->string (map char-upcase (string->list string))))

(define (capitalized word)
  (string-append (upper (substring word 0 1))
                 (substring word 1 (string-length word))))

(define (pascal-case name)
  (apply string-append (map capitalized (words name))))

(define (camel-case name)
  (let ((all (words name)))
    (apply string-append
           (cons (car all) (map capitalized (cdr all))))))

(define (upper-snake name)
  (upper name))

(define (kebab-case name)
  (join (words name) "-"))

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

;; ---- Lists ---------------------------------------------------------

(define (some? good? items)
  (and (not (null? items))
       (or (good? (car items))
           (some? good? (cdr items)))))

</style-specification-body>
</style-specification>
</style-sheet>
