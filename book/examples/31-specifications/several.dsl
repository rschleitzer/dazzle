<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY lib SYSTEM "lib.dsl" CDATA DSSSL>
]>
<style-sheet>
<style-specification id="plain" use="words">
<style-specification-body>

(element note
  (say (string-append "plain, with " who)))

</style-specification-body>
</style-specification>
<style-specification id="shouted" use="shouts">
<style-specification-body>

(element note
  (say (string-append "shouted, with " who)))

</style-specification-body>
</style-specification>
<external-specification id="words"  document="lib" specid="text">
<external-specification id="shouts" document="lib" specid="loud">
</style-sheet>
