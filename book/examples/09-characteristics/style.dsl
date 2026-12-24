<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-initial-value font-family-name "Times New Roman")
(declare-initial-value font-size 11pt)
(declare-initial-value line-spacing 14pt)

(define heading
  (style
    font-family-name: "Helvetica"
    font-weight: 'bold
    color: (color (color-space
                    "ISO/IEC 10179:1996//Color-Space Family::Device RGB")
                  0.6 0.1 0.1)))

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element title
  (make paragraph
    use: heading
    font-size: 20pt
    line-spacing: 24pt
    (process-children)))

(element (recipe title)
  (make paragraph
    use: heading
    font-size: 14pt
    line-spacing: 18pt
    (process-children)))

(element intro (make paragraph (process-children)))
(element item  (make paragraph (process-children)))
(element step  (make paragraph (process-children)))
(element note  (make paragraph (process-children)))
