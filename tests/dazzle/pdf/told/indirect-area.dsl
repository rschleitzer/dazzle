<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- the page number of an area of a node -->
(element doc (make simple-page-sequence page-width: 100mm page-height: 100mm font-size: 10pt line-spacing: 12pt
  center-footer: (number-indirect-sosofo (page-number first-area-of-node: (current-node)))
  (process-children)))
(element to (make paragraph (process-children)))
(element p (make paragraph (process-children)))
