<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The workbench: (try ...) reports the value of each of its arguments.
(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))
(define (try #!rest values)
  (let loop ((rest values))
    (if (null? rest)
        (empty-sosofo)
        (let ((shown (debug (car rest))))
          (loop (cdr rest))))))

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

;; A name that is a word of the target language gets an underscore.
(define (safe name reserved)
  (if (member name reserved)
      (string-append name "_")
      name))

(root
  (try
    (words "unit_price_cents")
    (words "email")
    (upper "order_state")
    (capitalized "order")
    (pascal-case "purchase_order")
    (camel-case "purchase_order")
    (camel-case "email")
    (upper-snake "order_state")
    (kebab-case "unit_price_cents")
    (string-append (upper-snake "order_state") "_" (upper "shipped"))
    (safe "default" '("class" "default" "function"))
    (safe "email" '("class" "default" "function"))))
