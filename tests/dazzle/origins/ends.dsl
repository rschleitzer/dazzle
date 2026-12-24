<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- What sets nothing at the end of a page sequence: every chapter is a
     sequence of pages of its own and ends with a paragraph without content
     and an element whose rule makes nothing. Their marks are on the last
     page of their chapter, though nothing of it is set behind them; and a
     rule of no length is a place, with nothing drawn. The third chapter
     fills its page, ten paragraphs of a line each: the paragraph without
     content behind them has no room there, is marked there all the same
     and says so; the fourth is the third with a letter in that paragraph,
     which begins its second page. -->
<style-sheet>
<style-specification>
<style-specification-body>
(element doc (process-children))
(element ch
  (make simple-page-sequence
    page-width: 120mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 13pt
    (process-children)))
(element p (make paragraph space-after: 4pt (process-children)))
(element a (empty-sosofo))
(element r (make rule orientation: 'horizontal length: 0pt line-thickness: 1pt))
</style-specification-body>
</style-specification>
</style-sheet>
