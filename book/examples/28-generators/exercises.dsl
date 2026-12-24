<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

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

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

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

(define (name-of node)
  (attribute-string "name" node))

(define (parts name node)
  (node-list->list (select-elements (children node) name)))

(define (quoted text)
  (string-append "\"" text "\""))

;; 1. "purchase_order" as a heading: "Purchase Order".
(define (title-case name)
  (join (map capitalized (words name)) " "))

;; 2. The statement that inserts a row, a question mark for each value.
(define (sql-insert record)
  (let ((names (map name-of (parts "field" record))))
    (string-append "INSERT INTO " (name-of record)
                   " (" (join names ", ") ")"
                   " VALUES ("
                   (join (map (lambda (name) "?") names) ", ")
                   ");")))

;; 3. The values of an enumeration as a constant.
(define (ts-values enum)
  (string-append "export const " (upper-snake (name-of enum)) "_VALUES = ["
                 (join (map quoted (map name-of (parts "value" enum))) ", ")
                 "] as const;"))

(element schema
  (sosofo-append
    (process-matching-children "record")
    (process-matching-children "enum")))

(element record
  (sosofo-append
    (line (title-case (name-of (current-node))))
    (line (sql-insert (current-node)))))

(element enum
  (line (ts-values (current-node))))
