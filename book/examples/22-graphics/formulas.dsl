<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The characters of a string, each with a math class.
(define (characters string class)
  (let loop ((rest (string->list string)))
    (if (null? rest)
        (empty-sosofo)
        (sosofo-append
          (make character
            char: (car rest)
            math-class: class)
          (loop (cdr rest))))))

(element notes
  (make simple-page-sequence
    page-width: 105mm   page-height: 148mm
    left-margin: 12mm   right-margin: 12mm
    top-margin: 12mm    bottom-margin: 12mm
    font-size: 10pt     line-spacing: 14pt
    (process-children)))

(element para
  (make paragraph
    space-after: 6pt
    (process-children)))

(element display
  (make paragraph
    quadding: 'center
    space-after: 6pt
    (process-children)))

(element math
  (make math-sequence
    (process-children)))

(element v
  (make sequence
    font-posture: 'italic
    (process-children)))

(element o
  (characters (data (current-node)) 'binary))

(element r
  (characters (data (current-node)) 'relation))

(element s
  (make script
    (process-children)))

(element sup
  (make math-sequence
    label: 'post-sup
    (process-children)))

(element sub
  (make math-sequence
    label: 'post-sub
    (process-children)))

(element frac
  (make fraction
    (process-children)))

(element num
  (make math-sequence
    label: 'numerator
    (process-children)))

(element den
  (make math-sequence
    label: 'denominator
    (process-children)))

(element paren
  (make fence
    (make sequence
      label: 'open
      (characters "(" 'opening))
    (make sequence
      label: 'close
      (characters ")" 'closing))
    (process-children)))

(element root
  (make radical
    (process-children)))

(element text
  (make unmath
    (process-children)))
