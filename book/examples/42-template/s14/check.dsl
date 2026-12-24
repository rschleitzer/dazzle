(define (check-file)
  (create-file
    "shop.generated/check.py"
    "# Makes one of every record of shop and shows it.
from Customer import Customer
from Article import Article

print(\"The records of shop:\\n\")
print(Customer())
print(Article())
"))
