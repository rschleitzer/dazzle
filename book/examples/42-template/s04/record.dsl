(define (record-file)
  (create-file
    (string-append
      "shop.generated/"
      (attribute-string "name" (current-node))
      ".py")
    ""))
