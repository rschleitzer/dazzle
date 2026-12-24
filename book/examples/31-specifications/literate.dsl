<!DOCTYPE sheet [
  <?IS10744 ArcBase DSSSL>
  <!NOTATION DSSSL PUBLIC
    "ISO/IEC 10179:1996//NOTATION DSSSL Architecture Definition Document//EN">
  <!ATTLIST #NOTATION DSSSL
            ArcQuant CDATA #FIXED "NAMELEN 64"
            ArcDTD   CDATA #FIXED "%DSSSLDTD"
            ArcDocF  NAME  #FIXED dsssl-specification
            ArcDataF NAME  #FIXED dsssl-specification>
  <!ENTITY % DSSSLDTD PUBLIC "ISO/IEC 10179:1996//DTD DSSSL Architecture//EN">

  <!ELEMENT sheet - - (part+)>
  <!ATTLIST sheet DSSSL NAME #FIXED dsssl-specification>
  <!ELEMENT part  - - (about, code)+>
  <!ATTLIST part  DSSSL NAME #FIXED style-specification
                  id    ID   #IMPLIED>
  <!ELEMENT about - - (#PCDATA)>
  <!ELEMENT code  - - CDATA>
  <!ATTLIST code  DSSSL NAME #FIXED style-specification-body>
]>
<sheet>
<part id="main">

<about>Lines of text are made by one procedure.</about>
<code>
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))
</code>

<about>A note says what it is, as long as 1 < 2 & nothing changes
that.</about>
<code>
(element note
  (say (if (< 1 2)
           "a note, & nothing escaped"
           "")))
</code>

</part>
</sheet>
