<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; A transformation, for tests/dazzle/session.mjs: run in an instance of
;; the engine that has set pages before, it writes what it writes in an
;; instance of its own. The classes of the transformation are bound for
;; -t sgml alone, and which backend a run has is said for every run.
(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(element doc (make element gi: "div" (process-children)))
(element sec (make element gi: "section" (process-children)))
(element p (make element gi: "p" (process-children)))
(element q (make element gi: "blockquote" (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
