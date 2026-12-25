# status.sh -- the exit status a run of dazzle must have, read from what it
# said. Sourced by the suites:
#
#   . "$ROOT/tests/dazzle/status.sh"
#   [ "$rc" -eq "$(want_rc "$WORK/$name.err")" ] || fail
#
# dazzle ends with 1 exactly where it reported an error -- a message of the
# kind E (or X, the parser's for a reference to an ID no element has) --, of
# the document or of the stylesheet, and with 0 where it said nothing or a
# warning. The reference ends with 0 after an error of the STYLESHEET, with
# every backend: its status speaks of the document alone. These suites held
# the port to that until 2026-12-25, when the program's status was made to
# say what a command line's status says; what a run WRITES is still held
# against the reference's goldens byte for byte, and so is every message.
# So a suite no longer wants 0 beside an expected error: it wants the status
# that follows from the messages, which are compared in their own right.
want_rc() { # <file with the run's standard error>
  if grep -Eq ':[EX]: ' "$1"; then echo 1; else echo 0; fi
}
