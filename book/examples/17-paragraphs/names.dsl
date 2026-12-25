<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-characteristic break-after-chars
  "UNREGISTERED::Dazzle//Characteristic::break-after-chars" "")
(declare-characteristic break-before-chars
  "UNREGISTERED::Dazzle//Characteristic::break-before-chars" "")
(declare-characteristic word-wrap-char
  "UNREGISTERED::Dazzle//Characteristic::word-wrap-char" #f)

(define (setting heading text)
  (make display-group
    space-after: 8pt
    (make paragraph
      font-weight: 'bold
      keep-with-next?: #t
      (literal heading))
    (make paragraph
      text)))

(define (typewriter behind before least sign)
  (make sequence
    font-family-name: "Courier"
    break-after-chars: behind
    break-before-chars: before
    hyphenation-remain-char-count: least
    hyphenation-push-char-count: least
    word-wrap-char: sign
    (process-children)))

(element notice
  (make simple-page-sequence
    page-width: 60mm
    page-height: 210mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    (process-children)))

(element p
  (sosofo-append
    (setting "Nothing said"
             (process-children))
    (setting "The places of a name"
             (with-mode places (process-children)))
    (setting "Five letters, and a sign"
             (with-mode signed (process-children)))))

(element name
  (typewriter "" "" 2 #f))

(mode places
  (element name
    (typewriter "-_/:" "." 2 #f)))

(mode signed
  (element name
    (typewriter "-_/:" "." 5 #\+)))
