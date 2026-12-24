<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element memo
  (literal (string-append "paragraphs: "
                          (node-list-length (children (current-node))))))
