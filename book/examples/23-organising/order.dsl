<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY shelf SYSTEM "shelf.dsl" CDATA DSSSL>
]>
<style-sheet>

<style-specification id="top" use="middle extra">
<style-specification-body>
(define who "top")

(root
  (let ((shown (debug (list who a b c (asks-who)))))
    (empty-sosofo)))
</style-specification-body>
</style-specification>

<style-specification id="middle" use="shelf">
<style-specification-body>
(define who "middle")
(define a "a from middle")
</style-specification-body>
</style-specification>

<style-specification id="extra">
<style-specification-body>
(define a "a from extra")
(define b "b from extra")
</style-specification-body>
</style-specification>

<external-specification id="shelf" document="shelf">

</style-sheet>
