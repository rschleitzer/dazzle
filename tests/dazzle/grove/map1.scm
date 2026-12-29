; map1.scm - node-list-map over what is made ON DEMAND.
;
; ASCII ONLY and no angle brackets in comments (the .scm is parsed as SGML).
;
; Every value is minted from the reference C++ dazzle.
;
; The nodes of a document type -- an element type, an attribute definition,
; a model group, a content token -- and the nodes of an attribute's value are
; no nodes of the tree: a property that leads to one makes it when it is
; asked. node-list-map calls its procedure for each member in a region of its
; own and gives that region back; a node the call made must be good behind
; it. So each list here is asked twice, member by member without the map and
; through it, and between the map and the reading stands work that fills
; the memory the calls gave back.

(declare-flow-object-class fi
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define nl "
")
(define (out s) (make fi data: (string-append s nl)))

(define (p prop nd)
  (if (node-list-empty? nd)
      'EMPTYNL
      (node-property prop (node-list-first nd) null: 'NULLACC default: 'NOTINCL)))

(define (show v)
  (cond ((symbol? v) (symbol->string v))
        ((string? v) (string-append "\"" v "\""))
        ((number? v) (number->string v))
        ((null? v) "()")
        ((pair? v) (string-append "(" (join v) ")"))
        ((node-list? v) (string-append "NL:" (number->string (node-list-length v))))
        ((equal? v #t) "#t")
        ((equal? v #f) "#f")
        (else "?")))

(define (join l)
  (if (null? l)
      ""
      (string-append (show (car l))
                     (if (null? (cdr l)) "" " ")
                     (join (cdr l)))))

; work between the map and the reading: strings made and dropped
(define (junk n)
  (if (= n 0)
      #t
      (let ((s (string-append "xxxxxxxxxxxxxxxxxxxxxxxx" (number->string n))))
        (junk (- n 1)))))

; what each member of a list says of itself, in order
(define (each prop v)
  (if (node-list-empty? v)
      '()
      (cons (p prop v) (each prop (node-list-rest v)))))

(define (report tag v)
  (make sequence
    (out (string-append tag " len=" (number->string (node-list-length v))))
    (out (string-append tag " cn=" (show (each 'class-name v))))
    (out (string-append tag " gi=" (show (each 'gi v))))
    (out (string-append tag " name=" (show (each 'name v))))
    (out (string-append tag " token=" (show (each 'token v))))
    (out (string-append tag " origin-cn=" (show (each 'class-name (node-list-map origin v)))))))

; the element type of each element, member by member ...
(define (types-direct nd)
  (if (node-list-empty? nd)
      (empty-node-list)
      (node-list (node-property 'element-type (node-list-first nd))
                 (types-direct (node-list-rest nd)))))
; ... and through the map
(define (types-mapped nd)
  (node-list-map (lambda (n) (node-property 'element-type n)) nd))

(define (attdefs nd)
  (node-list-map (lambda (n) (node-property 'attribute-defs n)) nd))
(define (groups nd)
  (node-list-map (lambda (n) (node-property 'model-group n null: (empty-node-list))) nd))
(define (tokens nd)
  (node-list-map (lambda (n) (node-property 'content-tokens n)) nd))
(define (values nd)
  (node-list-map (lambda (n) (node-list-map children (attributes n))) nd))

(element doc
  (let* ((kids (children (current-node)))
         (elems (select-by-class kids 'element))
         (direct (types-direct elems))
         (mapped (types-mapped elems))
         (j1 (junk 200))
         (defs (attdefs mapped))
         (j2 (junk 200))
         (mgs (groups mapped))
         (toks (tokens mgs))
         (j3 (junk 200))
         (vals (values elems))
         (j4 (junk 200)))
    (make sequence
      (report "direct" direct)
      (report "mapped" mapped)
      (out (string-append "same=" (show (node-list=? direct mapped))))
      (report "attdefs" defs)
      (report "groups" mgs)
      (report "tokens" toks)
      (report "values" vals)
      (out (string-append "values data=" (show (data vals)))))))
