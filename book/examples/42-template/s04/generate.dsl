<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY utilities SYSTEM "utilities.dsl">
<!ENTITY check     SYSTEM "check.dsl">
<!ENTITY record    SYSTEM "record.dsl">
]>

&utilities;
&check;
&record;

(element schema
  (sosofo-append
    (check-file)
    (process-children)))

(element record
  (record-file))
