<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (line address text)
  (make paragraph
    (make link
      destination: address
      (literal text))))

(element handbook
  (make simple-page-sequence
    page-width: 105mm   page-height: 148mm
    left-margin: 12mm   right-margin: 12mm
    top-margin: 12mm    bottom-margin: 14mm
    font-size: 9pt      line-spacing: 12pt
    (line (node-list-address (element-with-id "patch"))
          "To a node")
    (line (current-node-address)
          "To the current node")
    (line (idref-address "patch")
          "To an ID")
    (line (sgml-document-address "https://www.example.org/" "")
          "To another document")
    (process-matching-children "section")))

(element section
  (make display-group
    break-before: 'page
    (process-children)))

(element title
  (make paragraph
    font-weight: 'bold
    (process-children)))

(element para
  (make paragraph
    (process-children)))
