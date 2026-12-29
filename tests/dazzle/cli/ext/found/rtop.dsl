<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY lib SYSTEM "../ilib.dsl" CDATA DSSSL>
<!ENTITY % fancy "IGNORE">
<![%fancy;[
<!ENTITY word "fancy">
]]>
<!ENTITY word "plain">
]>
<style-sheet><style-specification use="l"><style-specification-body>
(root (literal "top &word; lib " lib-word))
</style-specification-body></style-specification>
<external-specification id="l" document="lib">
</style-sheet>
