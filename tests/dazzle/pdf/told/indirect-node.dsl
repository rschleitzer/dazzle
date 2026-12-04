<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- the pages of a node that is not the whole document -->
(element doc (make simple-page-sequence page-width: 100mm page-height: 100mm font-size: 10pt line-spacing: 12pt
  center-footer: (number-indirect-sosofo (total-node-page-numbers (node-list-first (children (current-node)))))
  (process-children)))
(element to (make paragraph (process-children)))
(element p (make paragraph (process-children)))
