<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- what a page model generates and decorates with, worked out where a
     page-sequence uses the model, with the node that is the current one
     there: each section is a page-sequence of the one model, its header says
     the title of its section and, set through a mode, the head of the
     document; a decoration area says "page x of y", y the page the last
     paragraph of the section is on -->
(mode last-page (default (current-node-page-number-sosofo)))
(mode running (element head (process-children)))
(define-page-model page
  (width 100mm) (height 40mm)
  (region (x-origin 10mm) (y-origin 15mm) (width 80mm) (height 17mm)
    (header (height 5mm)
      (generate (make paragraph font-size: 7pt line-spacing: 8pt
        (literal (attribute-string "title"))
        (literal ": ")
        (with-mode running (process-node-list (select-elements (children (parent (current-node))) "head")))))))
  (decorate (decoration-area
    (make included-container-area width: 40mm height: 4mm position-point-y: 4mm font-size: 7pt line-spacing: 8pt quadding: 'end
      (make paragraph (literal "page ") (page-number-sosofo) (literal " of ")
        (with-mode last-page (process-node-list (node-list-last (children (current-node)))))))
    placement-point-x: (- (decorated-area-width) 50mm)
    placement-point-y: (- (decorated-area-height) 2mm))))
(element doc (process-children))
(element head (empty-sosofo))
(element sec (make page-sequence initial-page-models: (list page) repeat-page-models: (list page) font-size: 10pt line-spacing: 12pt (process-children)))
(element p (make paragraph (process-children)))
