<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY switches  SYSTEM "switches.dsl">
<!ENTITY utilities SYSTEM "utilities.dsl">
<!ENTITY check     SYSTEM "check.dsl">
<!ENTITY record    SYSTEM "record.dsl">
<!ENTITY page      SYSTEM "page.dsl">
<!ENTITY script    SYSTEM "script.dsl">
]>

&switches;
&utilities;
&check;
&record;
&page;
&script;

(element schema
  (make directory
    path: (string-append (name-of (current-node)) generated-extension)
    (check-file)
    (page-file)
    (script-file)
    (process-children)))

(element record
  (record-file))
