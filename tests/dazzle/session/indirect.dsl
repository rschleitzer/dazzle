<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; A stylesheet with an indirect sosofo, for tests/dazzle/session.mjs: what
;; the head of its pages says is known only when the pages are, so the
;; document is run a second time and no builder is kept for a session. A
;; key and a change are then answered 'whole', as wherever they cannot be
;; set from what is kept.
(define-page-model page
  (width 120mm) (height 60mm)
  (region (x-origin 10mm) (y-origin 15mm) (width 100mm) (height 35mm)
    (header (height 5mm)
      (generate (make paragraph font-size: 7pt line-spacing: 8pt
        (general-indirect-sosofo
          (lambda (x y)
            (literal (string-append "page " (number->string x) " of " (number->string y))))
          (page-number) (total-node-page-numbers (ancestor "doc"))))))))
(element doc (process-children))
(element sec
  (make page-sequence initial-page-models: (list page) repeat-page-models: (list page)
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 13pt
    (process-children)))
(element p (make paragraph space-after: 4pt (process-children)))
(element q (make paragraph space-after: 4pt (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
