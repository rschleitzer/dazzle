(define (record-file)
  (create-file
    (string-append
      "shop.generated/"
      (attribute-string "name" (current-node))
      ".py")
    (string-append
"# A record of shop. Do not edit.
from dataclasses import dataclass


@dataclass
class "(attribute-string "name" (current-node))":
    full_name: str = None
    email: str = None
")))
