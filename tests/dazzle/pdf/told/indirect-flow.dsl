<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- an indirect sosofo in the flow of the page: what it holds could move
     the page break it is made of -->
(element doc (make simple-page-sequence page-width: 100mm page-height: 100mm font-size: 10pt line-spacing: 12pt (process-children)))
(element to (make paragraph (process-children)))
(element p (make paragraph (general-indirect-sosofo (lambda (x) (literal (number->string x))) (page-number)) (process-children)))
