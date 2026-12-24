<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY utilities SYSTEM "utilities.dsl">
<!ENTITY check     SYSTEM "check.dsl">
<!ENTITY record    SYSTEM "record.dsl">
<!ENTITY page      SYSTEM "page.dsl">
<!ENTITY script    SYSTEM "script.dsl">
]>

&utilities;
&check;
&record;
&page;
&script;

(element schema
  (sosofo-append
    (check-file)
    (page-file)
    (script-file)
    (process-children)))

(element record
  (record-file))
