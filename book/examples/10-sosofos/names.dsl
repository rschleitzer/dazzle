<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element recipe
  (let ((heading (process-matching-children "title"))
        (line    (make rule orientation: 'horizontal)))
    (sosofo-append
      line
      heading
      line
      (process-matching-children "steps"))))

(element title (make paragraph font-weight: 'bold (process-children)))

(element step
  (let ((number (literal (number->string (child-number)) ". "))
        (text   (process-children)))
    (make paragraph number text)))
