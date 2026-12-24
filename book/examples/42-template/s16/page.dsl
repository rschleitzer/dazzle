(define (page-file)
  (create-file
    (string-append
      (name-of (current-node))
      ".generated/index.html")
    "<!DOCTYPE html>
<html lang=\"en\">
<head>
<title>shop</title>
</head>
<body>
<h1>The records of shop</h1>
<ul>
<li>Customer</li>
<li>Article</li>
</ul>
</body>
</html>
"))
