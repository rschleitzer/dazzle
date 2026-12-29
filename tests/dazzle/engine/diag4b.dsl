<!DOCTYPE STYLE-SHEET PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<STYLE-SHEET>
<STYLE-SPECIFICATION ID=main>
<![CDATA[
; diag4b - the loop guard on the other way a stylesheet aims processing at a
; node of its choice: process-element-with-id. The rule of the element with
; the ID p1 processes that element again. The reference guards only the path
; of node lists and ends here with a memory fault (rc 139, no message); a
; crash is not a meaning, so this engine says what diag4 says, once, and goes
; on: the second paragraph is processed after the first.
(root (process-children))
(element doc (process-children))
(element p
  (if (equal? (id) "P1")
      (process-element-with-id "p1")
      (process-children)))
]]>
</STYLE-SPECIFICATION>
</STYLE-SHEET>
