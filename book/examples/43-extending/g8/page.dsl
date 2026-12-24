(define (page-file)
  (create-file
    "index.html"
    (string-append
<![CDATA[
"<!DOCTYPE html>
<html lang=\"en\">
<head>
<title>"(name-of (current-node))"</title>
</head>
<body>
<h1>The records of "(name-of (current-node))"</h1>
<ul>
"     (apply-to-records (lambda (node) (string-append
"<li>"(name-of node)"</li>
"     )))
"</ul>
</body>
</html>
"
]]>
)))
