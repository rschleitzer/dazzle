<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY parameters SYSTEM "parameters.scm">
  <!ENTITY blocks     SYSTEM "blocks.scm">
  <!ENTITY inlines    SYSTEM "inlines.scm">
]>
<style-sheet>

<style-specification id="print" use="common">
<style-specification-body>

;; The house stylesheet for reports: pages.

&parameters;
&blocks;
&inlines;

</style-specification-body>
</style-specification>

<style-specification id="outline" use="common">
<style-specification-body>

;; The headings of a report as lines of text, for -t sgml.

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define newline "
")

(default (empty-sosofo))

(element report
  (process-matching-children "section"))

(element section
  (make formatting-instruction
    data: (string-append (section-label (current-node))
                         (section-title (current-node))
                         newline)))

</style-specification-body>
</style-specification>

<style-specification id="common">
<style-specification-body>

;; What every specification of this file needs.

(define %number-sections?% #t)

(define (section-label section)
  (if %number-sections?%
      (string-append (number->string (child-number section)) ". ")
      ""))

(define (section-title section)
  (data (node-list-first (children section))))

</style-specification-body>
</style-specification>

</style-sheet>
