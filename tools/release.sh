#!/usr/bin/env bash
# tools/release.sh — the programs of this repository as one archive for the
# system it runs on: dazzle and onsgmls, each built with a profile, and
# dssslls, the language server.
#
#   tools/release.sh [outdir]          # default dist/
#
# What it needs:
#   scaly              the tool, on the PATH or named by $SCALY (https://scaly.io)
#   llvm-profdata      of the LLVM that scaly was built with (21), on the PATH,
#                      named by $PROFDATA, or under Homebrew's llvm@21; and that
#                      LLVM's clang, which links the instrumented program
#   git                to fetch the training material
#
# A machine without that LLVM borrows the profiles of one that has it:
#   RELEASE_PROFILES_OUT   a directory this run writes its profiles into,
#                      with the ESIS its training parses wrote and a line
#                      naming the commit of the training material
#   RELEASE_PROFILES   such a directory, written on another machine: this run
#                      builds nothing instrumented and trains nothing, and
#                      needs no llvm-profdata. A profile counts the blocks
#                      of the compiler's code before a target is chosen,
#                      and that code is the same for another processor in
#                      all but a few functions (measured 2026-12-24, Apple
#                      silicon's profiles for the Intel Mac: 20 of dazzle's
#                      3121 functions and 9 of onsgmls's 936 are another
#                      shape there). Those are built without their counts,
#                      and this script says how many, in its output and in
#                      the archive's VERSION; a profile of another commit,
#                      or one that fits more than a hundred functions of a
#                      program not, stops it. With a profile trained here
#                      a single one stops it, as ever. The checks of step 5
#                      are the same;
#                      the ESIS is held against the borrowed one. The
#                      Intel Mac's leg of the workflow goes this way, with
#                      the profiles of the leg for Apple silicon: Homebrew
#                      builds no LLVM 21 for that system any more.
#
# Two things a build machine may say:
#   RELEASE_SYSTEM     the system's name in the archive (windows-arm64), for
#                      a machine this script takes for another: it asks
#                      uname, and on Windows the registry -- a bash emulated
#                      on an arm64 Windows reports x86_64
#   RELEASE_SKIP       suites of step 5 this machine cannot run, by name
#                      ("pdf rtf") -- said in the output, never silently
#
# What it does:
#   1. stamps the version: `dazzle -v` of a released program says
#      "<version> <day> <commit>" (one line of dazzle/Cli.scaly, the command
#      line of the package, put back at the end)
#   2. builds dazzle and onsgmls instrumented (`scaly build --pgo-train`)
#   3. trains it on what the Scaly repository itself runs: ./mkp (the parser
#      and syntax generators, the literate tests) and the specification as HTML
#      and as PDF. Measured 2026-10-07: that profile takes 13 % off a
#      production code generator and 16 % off another -- more than a profile
#      made from one of those generators took off the other.
#      $SCALY_TRAIN names a checkout of github.com/rschleitzer/Scaly to train
#      on (it is written into: use a clone made for this); unset, one is
#      fetched.
#      onsgmls is trained on the documents those runs read: the grammar, the
#      literate tests and the specification, each parsed to its ESIS and once
#      more with -s, the parse alone.
#   4. builds both with their profiles
#   5. checks the result: the profiled dazzle must regenerate the training
#      checkout's generated files byte for byte (they are checked in there),
#      and pass every dazzle suite of this repository; the profiled onsgmls
#      must write the ESIS the instrumented one wrote, byte for byte
#      dssslls is built last, optimised and without a profile -- an editor
#      waits for it by the key, not by the minute --, and must say what it
#      knows of the language (`dssslls --knowledge`)
#   6. packs the three programs with what a first run needs beside them:
#        LICENSE, VERSION   the licence, and what this build is: the day and
#                           the commit, the pdf package, and the commit of
#                           the Scaly repository the profiles were trained on
#        README.txt         what lies in the archive, in a dozen lines
#        xml.dcl            the SGML declaration for XML: the first file on
#                           the command line of every run on an XML document
#        dsssl/             the catalog and the three DTDs that read a
#                           stylesheet, with the prolog -- dazzle carries
#                           them and needs no file; onsgmls and any other
#                           SGML tool that is to read a stylesheet do
#      with a checksum beside the archive
#
# The archive is named dazzle-<day>-<commit>-<system>: a version of the
# packages is published with a release and worked on in between, so the day
# and the commit are what tells two archives apart. The version is the one
# tools/version.sh names.
set -eu
cd "$(dirname "$0")/.."
ROOT="$PWD"
# compiling the engine recurses deeper than the default stack holds
ulimit -s 65520 2> /dev/null || true
OUT="${1:-dist}"
case "$OUT" in /*) ;; *) OUT="$ROOT/$OUT" ;; esac

SCALY="${SCALY:-$(command -v scaly || true)}"
[ -n "$SCALY" ] && [ -x "$SCALY" ] || { echo "release: FAIL — no scaly on the PATH (or \$SCALY)"; exit 1; }
# the training runs start it from other directories
case "$SCALY" in /*) ;; *) SCALY="$ROOT/$SCALY" ;; esac

BORROWED="${RELEASE_PROFILES:-}"
if [ -n "$BORROWED" ]; then
  case "$BORROWED" in /*) ;; *) BORROWED="$ROOT/$BORROWED" ;; esac
  for f in dazzle.profdata onsgmls.profdata trained; do
    [ -f "$BORROWED/$f" ] || { echo "release: FAIL — no $f in $BORROWED (RELEASE_PROFILES)"; exit 1; }
  done
fi
PROFDATA="${PROFDATA:-}"
if [ -z "$PROFDATA" ] && [ -z "$BORROWED" ]; then
  # the one of LLVM 21 first: a plain `llvm-profdata` on the PATH may be
  # another LLVM's, and that one refuses the raw profile by its version
  for c in llvm-profdata-21 /opt/homebrew/opt/llvm@21/bin/llvm-profdata /usr/local/opt/llvm@21/bin/llvm-profdata llvm-profdata; do
    if command -v "$c" > /dev/null 2>&1; then PROFDATA="$c"; break; fi
  done
fi
[ -n "$PROFDATA" ] || [ -n "$BORROWED" ] || { echo "release: FAIL — no llvm-profdata (LLVM 21) on the PATH (or \$PROFDATA)"; exit 1; }

EXE=""
case "$(uname -s)" in
  Darwin) os=darwin ;;
  Linux)  os=linux ;;
  MINGW*|MSYS*|CYGWIN*) os=windows; EXE=.exe ;;
  *) echo "release: FAIL — unknown system $(uname -s)"; exit 1 ;;
esac
case "$(uname -m)" in
  arm64|aarch64) arch=arm64 ;;
  x86_64|amd64)  arch=x86_64 ;;
  *) echo "release: FAIL — unknown machine $(uname -m)"; exit 1 ;;
esac
# an x64 shell on an arm64 Windows reports the shell's machine, not the
# system's, and its environment says AMD64 with it: the system's own
# environment in the registry names the machine (as Scaly's install.ps1 asks)
if [ "$os" = windows ]; then
  native="$(MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' reg.exe query \
      'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment' /v PROCESSOR_ARCHITECTURE 2> /dev/null \
    | tr -d '\r' | awk '$1 == "PROCESSOR_ARCHITECTURE" { print $NF }')"
  if [ "${native:-${PROCESSOR_ARCHITECTURE:-}}" = ARM64 ]; then arch=arm64; fi
fi
[ "$os" = linux ] && [ "$arch" = arm64 ] && arch=aarch64
SYSTEM="${RELEASE_SYSTEM:-$os-$arch}"

# the day and the commit: asked of git, or said by a build that has the tree
# without its history (RELEASE_DAY, RELEASE_COMMIT)
DAY="${RELEASE_DAY:-$(git log -1 --format=%cd --date=format:%Y-%m-%d)}"
COMMIT="${RELEASE_COMMIT:-$(git rev-parse --short=7 HEAD)}"
STAMP="$DAY-$COMMIT"
NAME="dazzle-$STAMP-$SYSTEM"

W="$(mktemp -d)"
V="$(tools/version.sh dazzle)"
PROGRAM="packages/dazzle/$V/programs/dazzle.scaly"
# the version line: in the command line, a module of the package
STAMPED="packages/dazzle/$V/dazzle/Cli.scaly"
cp "$STAMPED" "$W/Cli.scaly.kept"
trap 'cp "$W/Cli.scaly.kept" "$ROOT/$STAMPED"; rm -rf "$W"' EXIT

echo "release: $NAME"

# 1. the stamp
grep -q "^    StringC(\"$V\")\$" "$STAMPED" || { echo "release: FAIL — the version line of $STAMPED is not where it was"; exit 1; }
sed "s|^    StringC(\"$V\")\$|    StringC(\"$V $DAY $COMMIT\")|" "$W/Cli.scaly.kept" > "$STAMPED"

export SCALY_CACHE="$W/cache"

ONSGMLS="packages/opensp/$(tools/version.sh opensp)/programs/onsgmls.scaly"

# 2. instrumented
if [ -z "$BORROWED" ]; then
  echo "release: dazzle, instrumented"
  "$SCALY" build "$PROGRAM" --pgo-train -o "$W/dazzle-train$EXE" > "$W/train-build.log" 2>&1 \
    || { tail -20 "$W/train-build.log"; echo "release: FAIL — the instrumented build"; exit 1; }

  echo "release: onsgmls, instrumented"
  "$SCALY" build "$ONSGMLS" --pgo-train -o "$W/onsgmls-train$EXE" > "$W/onsgmls-train-build.log" 2>&1 \
    || { tail -20 "$W/onsgmls-train-build.log"; echo "release: FAIL — the instrumented build of onsgmls"; exit 1; }
fi

# 3. training
TRAIN="${SCALY_TRAIN:-}"
if [ -z "$TRAIN" ]; then
  TRAIN="$W/Scaly"
  echo "release: fetching the training material"
  # as it is in the repository: a Git for Windows that turns line ends on
  # checkout would hand the check below files nobody generated
  if [ -n "$BORROWED" ]; then
    # the commit the borrowed profiles were trained on: the ESIS of step 5
    # is held against what was parsed there
    material="$(sed -n 's/^material //p' "$BORROWED/trained")"
    [ -n "$material" ] || { echo "release: FAIL — $BORROWED/trained names no commit of the training material"; exit 1; }
    git -c core.autocrlf=false init -q "$TRAIN"
    git -C "$TRAIN" -c core.autocrlf=false fetch -q --depth 1 https://github.com/rschleitzer/Scaly "$material" \
      && git -C "$TRAIN" -c core.autocrlf=false checkout -q FETCH_HEAD \
      || { echo "release: FAIL — the training material at $material"; exit 1; }
  else
    git -c core.autocrlf=false clone -q --depth 1 https://github.com/rschleitzer/Scaly "$TRAIN"
  fi
fi
[ -x "$TRAIN/mkp" ] || { echo "release: FAIL — no mkp in $TRAIN"; exit 1; }
# which state of it: the profile is of what these runs do, and so are the
# size of the programs and what in them is fast (2026-12-25: the same engine
# came out an eighth smaller, and no slower, when the specification got its
# index terms and its pages of HTML took five times as long to write)
MATERIAL="$(git -C "$TRAIN" rev-parse HEAD 2> /dev/null || true)"
# (borrowed profiles are of the state they were trained on, whatever lies here)
[ -z "$BORROWED" ] || MATERIAL="$(sed -n 's/^material //p' "$BORROWED/trained")"
echo "release: the training material is the Scaly repository at ${MATERIAL:-a state git does not name}"
# The runs write line feeds on every system (SP_LINE_TERM, the reference's
# own switch): the files they regenerate are checked in that way, and step 5
# compares them byte for byte. On Windows the engine would write CR LF.
export SP_LINE_TERM=lf
train() { # the three runs with the engine $1
  ( cd "$TRAIN" && DAZZLE="$1" DAZZLE_REPO="$W/none" SCALY_HOME="$TRAIN" ./mkp ) > "$W/mkp.log" 2>&1 \
    || { tail -20 "$W/mkp.log"; return 1; }
  # The language book of the material, its pages and its PDF: books.sh lang
  # since 2026-12-25, when that book moved to the stylesheets for DocBook it
  # copies from dazy; html.sh and pdf.sh in a state before. Either runs the
  # listings of the book with the tool, for their Run buttons, and stops
  # without one: the tool is the one that builds here
  if [ -f "$TRAIN/docs/html.sh" ]; then
    ( cd "$TRAIN/docs" && DAZZLE="$1" SCALY="$SCALY" ./html.sh && DAZZLE="$1" ./pdf.sh ) > "$W/docs.log" 2>&1 \
      || { tail -20 "$W/docs.log"; return 1; }
  else
    ( cd "$TRAIN/docs" && DAZZLE="$1" SCALY="$SCALY" ./books.sh lang ) > "$W/docs.log" 2>&1 \
      || { tail -20 "$W/docs.log"; return 1; }
  fi
}
# onsgmls: the documents the runs above read, each to its ESIS (kept, for the
# check in step 5). The books are the large one -- a DocBook set with its
# DTD and every chapter an entity.
parse_all() { # the parses with the program $1, their output into the directory $2
  mkdir -p "$2"
  ( cd "$TRAIN" && for d in scaly.sgm tests/expressions.sgm tests/definitions.sgm tests/choose.sgm tests/controlflow.sgm; do
      "$1" "$d" > "$2/$(basename "$d").esis" 2> "$2/$(basename "$d").err" || exit 1
      "$1" -s "$d" > /dev/null 2>&1 || exit 1
    done ) || return 1
  # (the set of three handbooks, scaly-book.xml, in a state that has it; the
  # language book alone, scaly-spec.xml, in a state before)
  ( cd "$TRAIN/docs" && spec=scaly-book; [ -f "$spec.xml" ] || spec=scaly-spec
    SP_ENCODING=utf-8 "$1" "$spec.xml" > "$2/$spec.esis" 2> "$2/$spec.err" \
      && SP_ENCODING=utf-8 "$1" -s "$spec.xml" > /dev/null 2>&1 ) || return 1
}
if [ -n "$BORROWED" ]; then
  echo "release: the profiles of $(sed -n 's/^system //p' "$BORROWED/trained") -- nothing is trained here"
  cp "$BORROWED/dazzle.profdata" "$BORROWED/onsgmls.profdata" "$W/"
  mkdir -p "$W/esis-train"
  cp "$BORROWED"/esis/*.esis "$W/esis-train/" 2> /dev/null \
    || { echo "release: FAIL — no ESIS of the training parses in $BORROWED/esis"; exit 1; }
else
  echo "release: training"
  mkdir -p "$W/prof"
  LLVM_PROFILE_FILE="$W/prof/train-%p.profraw" train "$W/dazzle-train$EXE" \
    || { echo "release: FAIL — a training run"; exit 1; }
  ls "$W/prof"/*.profraw > /dev/null 2>&1 || { echo "release: FAIL — the training runs wrote no profile"; exit 1; }
  "$PROFDATA" merge -o "$W/dazzle.profdata" "$W/prof"/*.profraw

  mkdir -p "$W/prof-onsgmls"
  LLVM_PROFILE_FILE="$W/prof-onsgmls/train-%p.profraw" parse_all "$W/onsgmls-train$EXE" "$W/esis-train" \
    || { echo "release: FAIL — a training parse of onsgmls"; exit 1; }
  ls "$W/prof-onsgmls"/*.profraw > /dev/null 2>&1 || { echo "release: FAIL — the training parses wrote no profile"; exit 1; }
  "$PROFDATA" merge -o "$W/onsgmls.profdata" "$W/prof-onsgmls"/*.profraw

  # for a machine that cannot train
  if [ -n "${RELEASE_PROFILES_OUT:-}" ]; then
    P="$RELEASE_PROFILES_OUT"
    case "$P" in /*) ;; *) P="$ROOT/$P" ;; esac
    mkdir -p "$P/esis"
    cp "$W/dazzle.profdata" "$W/onsgmls.profdata" "$P/"
    cp "$W/esis-train"/*.esis "$P/esis/"
    printf 'system %s\nmaterial %s\ndazzle %s %s %s\n' "$SYSTEM" "$MATERIAL" "$V" "$DAY" "$COMMIT" > "$P/trained"
    echo "release: the profiles, for a machine that borrows them -> $P"
  fi
fi

# 4. the programs
# A profile trained here fits every function or the build is wrong. A
# borrowed one does not fit the few functions that are another shape for
# this processor; more than a few, and it is another program's.
MISFIT=0
if [ -n "$BORROWED" ]; then
  MISFIT=100
  of="$(sed -n 's/^dazzle //p' "$BORROWED/trained")"
  [ "$of" = "$V $DAY $COMMIT" ] || { echo "release: FAIL — the profiles in $BORROWED are of dazzle $of, and this is $V $DAY $COMMIT"; exit 1; }
fi
echo "release: dazzle and onsgmls with their profiles"
"$SCALY" build "$PROGRAM" --pgo "$W/dazzle.profdata" -o "$W/dazzle$EXE" > "$W/pgo-build.log" 2>&1 \
  || { tail -20 "$W/pgo-build.log"; echo "release: FAIL — the build with the profile"; exit 1; }
stale=$(grep -c 'profile data may be out of date\|function control flow change detected' "$W/pgo-build.log" || true)
[ "$stale" -le "$MISFIT" ] || { echo "release: FAIL — $stale warnings of a profile that does not fit the program"; exit 1; }
unfit="$stale of dazzle's functions"
"$SCALY" build "$ONSGMLS" --pgo "$W/onsgmls.profdata" -o "$W/onsgmls$EXE" > "$W/onsgmls-build.log" 2>&1 \
  || { tail -20 "$W/onsgmls-build.log"; echo "release: FAIL — onsgmls with the profile"; exit 1; }
stale=$(grep -c 'profile data may be out of date\|function control flow change detected' "$W/onsgmls-build.log" || true)
[ "$stale" -le "$MISFIT" ] || { echo "release: FAIL — $stale warnings of a profile that does not fit onsgmls"; exit 1; }
unfit="$unfit and $stale of onsgmls's"
[ -z "$BORROWED" ] || echo "release: built without their counts, being of another shape on this processor: $unfit"

# the language server: the engine is linked into it, stamped as above
echo "release: dssslls"
DSSSLLS="packages/dssslls/$(tools/version.sh dssslls)/programs/dssslls.scaly"
"$SCALY" build "$DSSSLLS" --release -o "$W/dssslls$EXE" > "$W/dssslls-build.log" 2>&1 \
  || { tail -20 "$W/dssslls-build.log"; echo "release: FAIL — the build of dssslls"; exit 1; }

# 5. the checks
said="$("$W/dazzle$EXE" -v < /dev/null 2>&1 | head -1 | sed 's/.*:I: //')"
[ "$said" = "\"dazzle\" version \"$V $DAY $COMMIT\"" ] || { echo "release: FAIL — the program says: $said"; exit 1; }
echo "release: checking — the training checkout regenerated"
git -C "$TRAIN" checkout -q -- . 2>/dev/null || true
train "$W/dazzle$EXE" || { echo "release: FAIL — the profiled program on the training runs"; exit 1; }
changed="$(git -C "$TRAIN" status --porcelain --untracked-files=no | grep -v ' docs/' || true)"
[ -z "$changed" ] || { echo "$changed" | head -10; echo "release: FAIL — the profiled program generates other files than are checked in"; exit 1; }
echo "release: checking — onsgmls parses as it did in training"
parse_all "$W/onsgmls$EXE" "$W/esis-check" || { echo "release: FAIL — a parse of the profiled onsgmls"; exit 1; }
for e in "$W/esis-train"/*.esis; do
  cmp -s "$e" "$W/esis-check/$(basename "$e")" || { echo "release: FAIL — the profiled onsgmls writes another ESIS for $(basename "$e" .esis)"; exit 1; }
done
unset SP_LINE_TERM
echo "release: checking — dssslls says what it knows"
"$W/dssslls$EXE" --knowledge > "$W/knowledge.json" 2> "$W/knowledge.err" < /dev/null \
  || { tail -5 "$W/knowledge.err"; echo "release: FAIL — dssslls --knowledge"; exit 1; }
# the answer names the three kinds it asked the engine for, and the engine's
# own extensions among them
for word in '"names"' '"extensions"' '"flow-object-classes"' 'simple-page-sequence' 'UNREGISTERED::'; do
  grep -q -- "$word" "$W/knowledge.json" || { echo "release: FAIL — dssslls --knowledge says nothing of $word"; exit 1; }
done
echo "release: checking — the suites"
failed=""
for d in cli coding engine flowobj fot framemark grove html mif pdf prims rtf specarena tex; do
  case " ${RELEASE_SKIP:-} " in *" $d "*) echo "  dazzle-$d: SKIPPED (RELEASE_SKIP)"; continue ;; esac
  if DAZZLE_PREBUILT="$W/dazzle$EXE" "tests/dazzle/$d/run.sh" > "$W/suite-$d.log" 2>&1; then
    echo "  $(tail -1 "$W/suite-$d.log" | cut -c1-100)"
  else
    echo "  dazzle-$d: FAIL"; tail -8 "$W/suite-$d.log" | sed 's/^/    /'; failed="$failed $d"
  fi
done
[ -z "$failed" ] || { echo "release: FAIL — suites:$failed"; exit 1; }

# 6. the archive
mkdir -p "$OUT" "$W/$NAME/dsssl"
cp "$W/dazzle$EXE" "$W/onsgmls$EXE" "$W/dssslls$EXE" LICENSE upstream/pubtext/xml.dcl "$W/$NAME/"
cp upstream/dsssl/catalog upstream/dsssl/dsssl.dtd upstream/dsssl/style-sheet.dtd upstream/dsssl/fot.dtd upstream/dsssl/builtins.dsl "$W/$NAME/dsssl/"
cat > "$W/$NAME/README.txt" <<'README'
dazzle -- a DSSSL engine, an SGML and XML parser, and a language server for
DSSSL stylesheets. https://github.com/rschleitzer/dazzle

  dazzle     the engine: dazzle -t pdf -o out.pdf -d style.dsl xml.dcl document.xml
  onsgmls    the parser: onsgmls xml.dcl document.xml writes the document's ESIS
  dssslls    the language server, started by an editor (the extension for
             Visual Studio Code of the same release brings it along)
  xml.dcl    the SGML declaration for XML: name it before an XML document
  dsssl/     the catalog and the DTDs that read a stylesheet. dazzle carries
             them; they are here for onsgmls and other SGML tools
             (SGML_CATALOG_FILES=<this directory>/dsssl/catalog)
  VERSION    what this build is; `dazzle -v` says the same
  LICENSE    the licence

The programs need nothing beside them and may lie anywhere: put them into a
directory of your PATH. install.sh and install.ps1 of the repository do that.
README

# the pdf package the programs were built with, by the git tree of its
# version directory -- what packages/pdf/published in its repository names
# for the version. The tree and not a commit: the same files give the same
# number wherever this runs, whether out of a checkout linked in as
# packages/pdf (it must be committed) or out of what scaly fetched.
PDFV="$(sed -n 's/^package pdf \([0-9.]*\) .*/\1/p' "packages/dazzle/$V/dazzle.scaly" | head -1)"
[ -n "$PDFV" ] || { echo "release: FAIL — the dazzle package does not declare the pdf package"; exit 1; }
if [ -d "packages/pdf/$PDFV" ]; then
  git -C "packages/pdf/$PDFV" diff --quiet HEAD -- . 2>/dev/null \
    || { echo "release: FAIL — the pdf checkout behind packages/pdf has uncommitted changes"; exit 1; }
  PDF="$(git -C "packages/pdf/$PDFV" rev-parse HEAD:./ 2>/dev/null)"
else
  PDF="$(sed -n 's/^tree //p' "${SCALY_PACKAGES:-${HOME:-$USERPROFILE}/.scaly/packages}/github.com/rschleitzer/pdf/packages/pdf/$PDFV.fetched" 2>/dev/null)"
fi
[ -n "$PDF" ] || { echo "release: FAIL — cannot tell which pdf package was built in"; exit 1; }
printf "dazzle $V %s %s for %s\npdf $PDFV tree %s\nhttps://github.com/rschleitzer/dazzle\n" "$DAY" "$COMMIT" "$SYSTEM" "$PDF" > "$W/$NAME/VERSION"
# what the profiles were trained on, and where they are another system's, whose
[ -z "$MATERIAL" ] || echo "profiles trained on https://github.com/rschleitzer/Scaly at $MATERIAL" >> "$W/$NAME/VERSION"
[ -z "$BORROWED" ] || echo "profile trained on $(sed -n 's/^system //p' "$BORROWED/trained"); built without their counts: $unfit" >> "$W/$NAME/VERSION"
if [ "$os" = windows ]; then
  ARCHIVE="$NAME.zip"
  ( cd "$W" && "$(cygpath -u "${SYSTEMROOT:-C:\\Windows}")/System32/tar.exe" -a -c -f "$(cygpath -w "$OUT/$ARCHIVE")" "$NAME" )
else
  ARCHIVE="$NAME.tar.gz"
  tar -czf "$OUT/$ARCHIVE" -C "$W" "$NAME"
fi
# two spaces before the name on every system: a sha256sum of Windows marks
# the file as binary there (" *"), and a `shasum -c` elsewhere then looks for
# a file of that name
( cd "$OUT" && { command -v sha256sum > /dev/null 2>&1 && sha256sum "$ARCHIVE" || shasum -a 256 "$ARCHIVE"; } \
    | sed 's/^\([0-9a-f]*\) \*/\1  /' > "$ARCHIVE.sha256" )
echo "release: OK -> $OUT/$ARCHIVE ($(du -h "$OUT/$ARCHIVE" | cut -f1))"
