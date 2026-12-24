(define (record-file)
  (create-file
    (string-append
      "shop.generated/"
      (attribute-string "name" (current-node))
      ".py")
    "# A record of shop. Do not edit.
from dataclasses import dataclass


@dataclass
class Customer:
    full_name: str = None
    email: str = None
"))
