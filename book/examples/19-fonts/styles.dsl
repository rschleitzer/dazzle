<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (sample weight posture word)
  (make paragraph
    font-family-name: "Times"
    font-weight: weight
    font-posture: posture
    (literal word)))

(root
  (make simple-page-sequence
    (sample 'light 'upright "light")
    (sample 'medium 'upright "medium")
    (sample 'semi-bold 'upright "semibold")
    (sample 'bold 'upright "bold")
    (sample 'ultra-bold 'upright "ultrabold")
    (sample 'medium 'oblique "oblique")
    (sample 'medium 'italic "italic")
    (sample 'bold 'italic "bolditalic")))
