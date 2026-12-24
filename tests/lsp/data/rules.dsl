;; Rules of the fixture, taken in by an entity.
(element title
  (make paragraph
    font-size: (heading-size 1)
    font-weight: 'bold
    keep-with-next?: #t
    (with-mode plain (process-children))))

(element (doc p)
  (make paragraph
    space-before: (library-space)
    (process-matching-children "em")))

(mode plain
  (element em
    (make sequence
      font-posture: 'italic
      (process-children))))
