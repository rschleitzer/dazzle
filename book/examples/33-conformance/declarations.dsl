<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<char-repertoire name="UNREGISTERED::Example//Character Repertoire::Mine">
<standard-chars>smiley 9786</standard-chars>
<style-specification-body>

(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))

(root
  (let ((seen (debug (equal? #\smiley #\U-263A))))
    (empty-sosofo)))

</style-specification-body>
</style-specification>
</style-sheet>
