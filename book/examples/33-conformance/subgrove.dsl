<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; What goes through the whole grove from its root. Each question is
;; asked in a rule of its own, so that one that fails does not take the
;; others with it.

(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))

(define (shown value)
  (let ((seen (debug value)))
    (empty-sosofo)))

(define (doc)
  (node-property 'document-element (current-node)))

(define (sections)
  (select-elements (children (doc)) "sec"))

(root
  (sosofo-append
    (with-mode below   (process-node-list (current-node)))
    (with-mode above   (process-node-list (current-node)))
    (with-mode order   (process-node-list (current-node)))
    (with-mode in-tree (process-node-list (current-node)))))

;; The paragraphs below the document element: there are three.
(mode below
  (root (shown (node-list-length (q-element "p" (doc))))))

;; The same question without a node list: below the current node, which
;; is the root of the grove here.
(mode above
  (root (shown (node-list-length (q-element "p")))))

;; Is the first section before the last in the order of the grove?
(mode order
  (root (shown (grove-before? (node-list-first (sections))
                              (node-list-last (sections))))))

;; ... and in the order of the tree?
(mode in-tree
  (root (shown (tree-before? (node-list-first (sections))
                             (node-list-last (sections))))))
