<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element guide
  (make simple-page-sequence
    page-width: 105mm   page-height: 148mm
    left-margin: 12mm   right-margin: 12mm
    top-margin: 12mm    bottom-margin: 12mm
    (make external-graphic
      entity-system-id: "broken.svg"
      display?: #t)
    (make external-graphic
      entity-system-id: "nowhere.png"
      display?: #t)))
