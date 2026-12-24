<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY text.dsl   SYSTEM "text.dsl"   CDATA DSSSL>
  <!ENTITY schema.dsl SYSTEM "schema.dsl" CDATA DSSSL>
]>

<!-- A generated file that begins with a text kept in a file. -->

<style-sheet>
<style-specification id="prelude" use="text schema">
<style-specification-body>

(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")

(define read-entity
  (external-procedure "UNREGISTERED::James Clark//Procedure::read-entity"))

(element schema
  (make entity
    system-id: "money.ts"
    (notice "//" (name-of (current-node)))
    (line)
    (make formatting-instruction
      data: (read-entity "prelude.txt"))
    (line)
    (line "export const currency: string = " (c-string "EUR") ";")))

</style-specification-body>
</style-specification>
<external-specification id="text"   document="text.dsl"   specid="text">
<external-specification id="schema" document="schema.dsl" specid="schema">
</style-sheet>
