<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- Text in Han and kana: the backend writes a character of JIS X 0208
     as two bytes in a font of character set 128, behind its Unicode
     number; a character no table has as its number and a question mark;
     and a backslash, which that character set has no place for, in
     another. The golden is the reference's. -->
<style-sheet>
<style-specification>
<style-specification-body>
(element doc (make simple-page-sequence (process-children)))
(element p (make paragraph font-size: 10pt language: (if (last-sibling?) (quote JA) #f) font-family-name: (if (first-sibling?) "Times New Roman" "Arial") (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
