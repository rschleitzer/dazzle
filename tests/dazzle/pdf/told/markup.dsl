<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- a specification whose SGML has an error: markup in a comment of the
     expression language is markup. Told, and the exit code says that the
     specification is not set as it stands -->
;; a line break, as <br> in HTML
(element doc (make simple-page-sequence font-size: 10pt line-spacing: 12pt (process-children)))
(element to (make paragraph (process-children)))
(element p (make paragraph (process-children)))
