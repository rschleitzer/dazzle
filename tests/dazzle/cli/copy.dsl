; file-copy: a file laid, byte for byte, beside the files the transformation
; writes -- and the question a stylesheet asks before it makes one. The
; script beside this file makes src/ (a file of every byte value and every
; kind of line end, another of other bytes, an empty one) and there/ (a copy
; that may not be written, and a file of other bytes) and reads what the run
; leaves; under -t pdf the same stylesheet must write and say nothing.
(declare-flow-object-class element "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class entity "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class directory "UNREGISTERED::Dazzle//Flow Object Class::directory")
(declare-flow-object-class file-copy "UNREGISTERED::Dazzle//Flow Object Class::file-copy")

; #f in an engine without the procedure, and then no class is known
(define class-known?
  (or (external-procedure "UNREGISTERED::Dazzle//Procedure::flow-object-class?")
      (lambda (id) #f)))
(define (known id) (if (class-known? id) "yes" "no"))

(root
  (make simple-page-sequence
    ; directories made, all levels
    (make file-copy source: "src/all.bin" system-id: "a/b/c/all.bin")
    (make directory path: "site"
      ; below the directory that is open, as an entity's file
      (make file-copy source: "src/all.bin" system-id: "fig/all.bin")
      ; the same again: nothing
      (make file-copy source: "src/all.bin" system-id: "fig/all.bin")
      ; another source for a name written in this run: nothing where it
      ; has the same bytes, else said, and the first stays
      (make file-copy source: "there/same.bin" system-id: "fig/all.bin")
      (make file-copy source: "src/other.bin" system-id: "fig/all.bin")
      (make entity system-id: "page.txt" (literal "page")))
    ; the source is the destination
    (make file-copy source: "src/all.bin" system-id: "src/all.bin")
    ; lying there with these bytes: not opened for writing
    (make file-copy source: "src/all.bin" system-id: "there/same.bin")
    ; lying there with other bytes: written
    (make file-copy source: "src/all.bin" system-id: "there/old.bin")
    (make file-copy source: "src/empty.bin" system-id: "a/empty.bin")
    ; a file URL is its path, as for the picture of an external-graphic
    (make file-copy source: "file://src/all.bin" system-id: "a/url.bin")
    ; two points in a name are no part ".."
    (make file-copy source: "src/all.bin" system-id: "a/..b/all.bin")
    ; recorded for a port and played back
    (make mark
      (make sequence label: 'over-mark
        (make file-copy source: "src/all.bin" system-id: "port/all.bin"))
      (empty-sosofo))
    ; what cannot be read
    (make file-copy source: "src/none.bin" system-id: "a/none.bin")
    (make file-copy source: "src" system-id: "a/dir.bin")
    ; names that leave the output, or are none
    (make file-copy source: "src/all.bin" system-id: "")
    (make file-copy source: "src/all.bin" system-id: "/all.bin")
    (make file-copy source: "src/all.bin" system-id: "a/../../all.bin")
    (make file-copy source: "src/all.bin" system-id: "..")
    ; the run goes on, and its other output is whole
    (make element gi: "known"
      attributes: (list (list "file-copy" (known "UNREGISTERED::Dazzle//Flow Object Class::file-copy"))
                        (list "directory" (known "UNREGISTERED::Dazzle//Flow Object Class::directory"))
                        (list "element" (known "UNREGISTERED::James Clark//Flow Object Class::element"))
                        (list "paragraph" (known "ISO/IEC 10179:1996//Flow Object Class::paragraph"))
                        (list "sequence" (known "ISO/IEC 10179:1996//Flow Object Class::sequence"))
                        (list "page-footnote" (known "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote"))
                        (list "nonsense" (known "UNREGISTERED::Nobody//Flow Object Class::nonsense"))
                        (list "of-the-standard" (known "ISO/IEC 10179:1996//Flow Object Class::nonsense")))
      (empty-sosofo))
    (make paragraph (literal "end"))))
