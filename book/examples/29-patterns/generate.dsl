<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY typescript.dsl SYSTEM "typescript.dsl" CDATA DSSSL>
  <!ENTITY sql.dsl        SYSTEM "sql.dsl"        CDATA DSSSL>
]>

<!-- The generator of the shop: which files, where. -->

<style-sheet>
<style-specification id="all" use="typescript sql">
<style-specification-body>

;; Where the files go: -V output=DIRECTORY names another place.
(define output "generated")

(element schema
  (make directory
    path: output
    (ts-file)
    (sql-file)))

</style-specification-body>
</style-specification>
<style-specification id="database" use="sql">
<style-specification-body>

(element schema
  (make directory
    path: "database"
    (sql-file)))

</style-specification-body>
</style-specification>
<external-specification id="typescript" document="typescript.dsl"
                        specid="typescript">
<external-specification id="sql" document="sql.dsl" specid="sql">
</style-sheet>
