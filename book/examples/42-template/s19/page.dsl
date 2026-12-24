(define (page-file)
  (create-file
    (string-append
      (name-of (current-node))
      generated-extension
      "/index.html")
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
"     (apply-to-fields (lambda (node) (string-append
"<li>"(name-of node)"</li>
"     )))
"</ul>
</body>
</html>
"
]]>
)))
