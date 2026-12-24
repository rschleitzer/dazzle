<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (title-of node)
  (node-list-first (select-elements (children node) "title")))

(element cookbook
  (make simple-page-sequence
    font-size: 11pt
    line-spacing: 14pt
    (process-matching-children "title")
    (with-mode contents
      (process-matching-children "recipe"))
    (process-matching-children "recipe")))

(mode contents
  (element recipe
    (make paragraph
      (make link
        destination: (node-list-address (current-node))
        (with-mode plain
          (process-node-list (title-of (current-node)))))
      (make leader (literal "."))
      (current-node-page-number-sosofo))))

(mode plain
  (element title (process-children)))

(mode page
  (element recipe (current-node-page-number-sosofo)))

(element see
  (let ((target (element-with-id (attribute-string "ref"))))
    (make link
      destination: (node-list-address target)
      (with-mode plain (process-node-list (title-of target)))
      (literal " (page ")
      (with-mode page (process-node-list target))
      (literal ")"))))

(element recipe
  (make display-group
    break-before: 'page
    (process-children)))

(element title
  (make paragraph
    font-size: 16pt
    line-spacing: 20pt
    font-weight: 'bold
    space-after: 6pt
    (process-children)))

(element intro (make paragraph (process-children)))
(element item  (make paragraph (process-children)))
(element step  (make paragraph (process-children)))
(element note  (make paragraph space-before: 6pt (process-children)))
(element em    (make sequence font-posture: 'italic (process-children)))
