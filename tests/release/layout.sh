#!/usr/bin/env bash
# tests/release/layout.sh — what a run of the release workflow builds and
# what it lays out, tried without a workflow and without GitHub:
# tools/release-plan.sh for the runs one can dispatch, and
# tools/release-publish.sh against a stand-in for gh that keeps a release
# as a directory (tests/release/stand-in/gh).
#
#   tests/release/layout.sh [scratch directory]
#
# The cases are those a release meets: every system built and proved; one
# not built, with and without leave to go without it; such a system handed
# in later, by a run of its own and by the failed jobs run again; an
# archive that no proof installed; a release whose laying out was broken
# off; the books in another language, whole, lacking one, and none. It
# needs bash and sha256sum or shasum, and builds nothing.
set -u
cd "$(dirname "$0")/../.."
ROOT="$PWD"
S="${1:-}"
# (a scratch directory of its own making is taken away again; one that was named stays, to look into)
if [ -z "$S" ]; then S="$(mktemp -d)"; trap 'rm -rf "$S"' EXIT; fi
mkdir -p "$S"
S="$(cd "$S" && pwd)"
rm -rf "$S/gh" "$S/run"
mkdir -p "$S/gh" "$S/run"

SYSTEMS="darwin-arm64 darwin-x86_64 linux-x86_64 linux-aarch64 windows-x86_64 windows-arm64"
TAG=2026-01-31-0123abc
SHA=0123abc4567890123456789012345678901234ff
REPO=someone/dazzle

checks=0; failed=""
check() { # name, then a command that must succeed
  checks=$((checks + 1))
  local name="$1"; shift
  if ! "$@" > "$S/run/check.out" 2>&1; then failed="$failed\n  $name"; echo "  FAILED: $name"; sed 's/^/    /' "$S/run/check.out" | head -8; fi
}
sum() { if command -v sha256sum > /dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -c1-64; }
alike() { [ -f "$1" ] && [ -f "$2" ] && [ "$(sum "$1")" = "$(sum "$2")" ]; }    # (no cmp: a bare system has none)

# ---- the stand-in for gh: a release is the directory $GH_RELEASES/<tag>
export PATH="$ROOT/tests/release/stand-in:$PATH"
export GH_RELEASES="$S/gh"

# ---- what a run hands to the publishing: files that are no archives, named
# and laid out as a run's are
archive_of() { case "$1" in windows-*) echo "dazzle-$TAG-$1.zip" ;; *) echo "dazzle-$TAG-$1.tar.gz" ;; esac; }
target_of() {
  case "$1" in
    darwin-arm64) echo darwin-arm64 ;; darwin-x86_64) echo darwin-x64 ;;
    linux-x86_64) echo linux-x64 ;;    linux-aarch64) echo linux-arm64 ;;
    windows-x86_64) echo win32-x64 ;;  windows-arm64) echo win32-arm64 ;;
  esac
}
file() { # directory, name, what is in it
  printf '%s\n' "$3" > "$1/$2"
  printf '%s  %s\n' "$(sum "$1/$2")" "$2" > "$1/$2.sha256"
}
run_of() { # a run named $1, built at the time $2: the systems $3, proved those of $4; whole unless $5 says only
  local d="$S/run/$1" s
  rm -rf "$d"; mkdir -p "$d/dist" "$d/proofs"
  for s in $3; do
    file "$d/dist" "$(archive_of "$s")" "the programs for $s, built $2"
    file "$d/dist" "dsssl-0.3.0-$(target_of "$s").vsix" "the extension for $s, packed $2"
  done
  for s in $4; do cat "$d/dist/$(archive_of "$s").sha256" > "$d/proofs/proved-$s"; done
  file "$d/dist" "dsssl-0.3.0.vsix" "the extension without a program, packed $2"
  if [ "${5:-whole}" = whole ]; then
    file "$d/dist" "dazzle-$TAG-web.tar.gz" "the web package, built $2"
    for s in install user developer; do file "$d/dist" "dazzle-$TAG-$s.pdf" "the book $s, set $2"; file "$d/dist" "dazzle-$TAG-$s.de.pdf" "the book $s in German, set $2"; done
  fi
}
publish() { # a run's name, then the options
  local d="$S/run/$1"; shift
  "$ROOT/tools/release-publish.sh" --tag "$TAG" --commit "$SHA" --repository "$REPO" "$@" "$d/dist" "$d/proofs" > "$S/run/publish.out" 2>&1
}
A="$S/gh/$TAG/assets"
hangs() { [ -f "$A/$1" ] && [ -f "$A/$1.sha256" ]; }
hangs_not() { [ ! -e "$A/$1" ] && [ ! -e "$A/$1.sha256" ]; }
count() { [ "$(ls "$A" | wc -l | tr -d ' ')" = "$1" ]; }
is() { [ "$(cat "$S/gh/$TAG/$1")" = "$2" ]; }
says() { grep -q -- "$1" "$S/gh/$TAG/notes"; }
says_not() { ! grep -q -- "$1" "$S/gh/$TAG/notes"; }
said() { grep -q -- "$1" "$S/run/publish.out"; }
newest() { [ "$(grep -c -x "$TAG" "$S/gh/latest" 2> /dev/null || true)" = "$1" ]; }
same() { alike "$A/$2" "$S/run/$1/dist/$2"; }
sums_right() { # SHA256SUMS names every file but the checksums and itself, each with its checksum
  local n=0 f h
  while read -r h f; do
    [ "$(sum "$A/$f")" = "$h" ] || return 1
    n=$((n + 1))
  done < "$A/SHA256SUMS"
  [ "$n" = "$(ls "$A" | grep -v -e '\.sha256$' -e '^SHA256SUMS$' | wc -l | tr -d ' ')" ]
}
fresh() { rm -rf "$S/gh"; mkdir -p "$S/gh"; }

# ---- 1. everything built and proved
fresh
run_of green monday "$SYSTEMS" "$SYSTEMS"
check "all green: laid out" publish green
check "all green: forty files and SHA256SUMS" count 41
check "all green: SHA256SUMS" sums_right
check "all green: out" is prerelease false
check "all green: the newest" newest 1
check "all green: the notes lack nothing" says_not 'Not in this release'
check "all green: the notes name the systems" says '`darwin-arm64`, `darwin-x86_64`, `linux-x86_64`, `linux-aarch64`, `windows-x86_64`, `windows-arm64`'
check "all green: the three books hang" eval 'hangs "dazzle-$TAG-install.pdf" && hangs "dazzle-$TAG-user.pdf" && hangs "dazzle-$TAG-developer.pdf"'
check "all green: the notes name the three books" eval 'says "dazzle-$TAG-install.pdf" && says "dazzle-$TAG-user.pdf" && says "dazzle-$TAG-developer.pdf"'
check "all green: the three books in German hang" eval 'hangs "dazzle-$TAG-install.de.pdf" && hangs "dazzle-$TAG-user.de.pdf" && hangs "dazzle-$TAG-developer.de.pdf"'
check "all green: the notes name the three books in German" says "^- \`dazzle-$TAG-install\.de\.pdf\`, \`dazzle-$TAG-user\.de\.pdf\`, \`dazzle-$TAG-developer\.de\.pdf\`: the same three books in German\.\$"
# ... and the same run's publishing once more changes nothing
cp "$A/SHA256SUMS" "$S/run/sums.before"
check "all green, again: goes" publish green
check "all green, again: only SHA256SUMS was replaced" eval '[ "$(sort -u "$S/gh/$TAG/replaced")" = SHA256SUMS ]'
check "all green, again: the same SHA256SUMS" alike "$A/SHA256SUMS" "$S/run/sums.before"
check "all green, again: not made the newest twice" newest 1

# ---- 2. no machine for Apple silicon: neither Mac is built
fresh
REST="linux-x86_64 linux-aarch64 windows-x86_64 windows-arm64"
run_of nomac monday "$REST" "$REST"
check "no Mac: nothing is laid out" eval '! publish nomac'
check "no Mac: it says which system and what to do" said 'darwin-arm64 was not built and proved: nothing is laid out (run the failed jobs again; or dispatch with without=darwin-arm64)'
check "no Mac: no release was made" test ! -d "$S/gh/$TAG"
# leave for one of the two is not leave for the other
check "no Mac, without one: nothing is laid out" eval '! publish nomac --without darwin-arm64'
check "no Mac, without one: no release was made" test ! -d "$S/gh/$TAG"

# ---- 3. ... and with leave to go without both
check "without the Macs: laid out" publish nomac --without "darwin-arm64 darwin-x86_64"
check "without the Macs: thirty-two files and SHA256SUMS" count 33
check "without the Macs: SHA256SUMS" sums_right
check "without the Macs: out and the newest" eval 'is prerelease false && newest 1'
check "without the Macs: the notes say what it has not" says 'Not in this release yet:\*\* `darwin-arm64`, `darwin-x86_64`\.'
check "without the Macs: a warning for each" eval '[ "$(grep -c "^::warning::darwin-" "$S/run/publish.out")" = 2 ]'
check "without the Macs: no archive of one" hangs_not "$(archive_of darwin-arm64)"

# ---- 4. the Macs handed in by a run of their own, a day later: its package
# without a program is another file than the release's, and is not taken
run_of macs tuesday "darwin-arm64 darwin-x86_64" "darwin-arm64 darwin-x86_64" only
cp "$A/dsssl-0.3.0.vsix" "$S/run/bare.before"
check "handed in: goes" publish macs --only "darwin-arm64 darwin-x86_64"
check "handed in: forty files and SHA256SUMS" count 41
check "handed in: SHA256SUMS" sums_right
check "handed in: the archive and the package of each" eval 'hangs "$(archive_of darwin-arm64)" && hangs dsssl-0.3.0-darwin-arm64.vsix && hangs "$(archive_of darwin-x86_64)" && hangs dsssl-0.3.0-darwin-x64.vsix'
check "handed in: the package without a program is the release's" alike "$A/dsssl-0.3.0.vsix" "$S/run/bare.before"
check "handed in: the notes lack nothing" says_not 'Not in this release'
check "handed in: not made the newest again" newest 1
check "handed in: only SHA256SUMS was replaced" eval '[ "$(sort -u "$S/gh/$TAG/replaced")" = SHA256SUMS ]'
# a system that hangs is not handed in twice
run_of macs2 wednesday "darwin-arm64" "darwin-arm64" only
check "handed in twice: goes" publish macs2 --only darwin-arm64
check "handed in twice: the first one stays" same macs "$(archive_of darwin-arm64)"
check "handed in twice: said" said "$(archive_of darwin-arm64) hangs on the release and is another file than this run made"
check "handed in twice: SHA256SUMS" sums_right

# ---- 5. the same, by the failed jobs of the first run run again: the four
# archives are the files they were, the packages were packed anew
fresh
check "run again: the release without the Macs" publish nomac --without "darwin-arm64 darwin-x86_64"
run_of again monday "$SYSTEMS" "$SYSTEMS"
for s in $SYSTEMS; do file "$S/run/again/dist" "dsssl-0.3.0-$(target_of "$s").vsix" "the extension for $s, packed anew"; done
check "run again: goes" publish again --without "darwin-arm64 darwin-x86_64"
check "run again: forty files and SHA256SUMS" count 41
check "run again: SHA256SUMS" sums_right
check "run again: a package that hung is the one that hung" same nomac dsssl-0.3.0-linux-x64.vsix
check "run again: the Macs' packages are this run's" same again dsssl-0.3.0-darwin-x64.vsix
check "run again: the notes lack nothing" says_not 'Not in this release'
check "run again: not made the newest again" newest 1
check "run again: only SHA256SUMS was replaced" eval '[ "$(sort -u "$S/gh/$TAG/replaced")" = SHA256SUMS ]'

# ---- 6. an archive that was built, and no proof installed it
fresh
run_of unproved monday "$SYSTEMS" "$REST darwin-arm64"
check "not proved: nothing is laid out" eval '! publish unproved'
check "not proved: it says which" said 'darwin-x86_64 was not built and proved'
check "not proved, with leave: laid out" publish unproved --without darwin-x86_64
check "not proved, with leave: neither its archive nor its package" eval 'hangs_not "$(archive_of darwin-x86_64)" && hangs_not dsssl-0.3.0-darwin-x64.vsix'
check "not proved, with leave: thirty-six files and SHA256SUMS" count 37
check "not proved, with leave: SHA256SUMS" sums_right
# a proof of another archive than the one that lies here is none
fresh
run_of other monday "$SYSTEMS" "$SYSTEMS"
file "$S/run/other/dist" "$(archive_of linux-aarch64)" "the programs for linux-aarch64, built later"
check "proved another archive: nothing is laid out" eval '! publish other'
check "proved another archive: it says which" said 'linux-aarch64 was not built and proved'
# a file that is not what its checksum was made of
fresh
run_of damaged monday "$SYSTEMS" "$SYSTEMS"
echo "cut short" > "$S/run/damaged/dist/dazzle-$TAG-user.pdf"
check "a damaged file: nothing is laid out" eval '! publish damaged'
check "a damaged file: it says which" said "dazzle-$TAG-user.pdf is not the file its checksum was made of"
check "a damaged file: no release was made" test ! -d "$S/gh/$TAG"
# a system proved and its package missing; no book
fresh
run_of bare monday "$SYSTEMS" "$SYSTEMS"
rm "$S/run/bare/dist/dsssl-0.3.0-win32-arm64.vsix"
check "no package for a system: nothing is laid out" eval '! publish bare && said "the extension.s package for it is not here"'
run_of bookless monday "$SYSTEMS" "$SYSTEMS"
rm "$S/run/bookless/dist/dazzle-$TAG-developer.pdf"
check "one book of the three missing: nothing is laid out" eval '! publish bookless && said "dazzle-$TAG-developer.pdf is not here" && [ ! -d "$S/gh/$TAG" ]'

# ---- 7. the books in another language: whole, or nothing is laid out; a run
# that made none lays the English ones out; a language is found by the names
fresh
run_of halved monday "$SYSTEMS" "$SYSTEMS"
rm "$S/run/halved/dist/dazzle-$TAG-user.de.pdf"
check "one book in German missing: nothing is laid out" eval '! publish halved && said "dazzle-$TAG-user.de.pdf is not here" && [ ! -d "$S/gh/$TAG" ]'
run_of blurred monday "$SYSTEMS" "$SYSTEMS"
echo "cut short" > "$S/run/blurred/dist/dazzle-$TAG-install.de.pdf"
check "a damaged book in German: nothing is laid out" eval '! publish blurred && said "dazzle-$TAG-install.de.pdf is not the file its checksum was made of" && [ ! -d "$S/gh/$TAG" ]'
run_of english monday "$SYSTEMS" "$SYSTEMS"
rm "$S/run/english/dist/"*.de.pdf "$S/run/english/dist/"*.de.pdf.sha256
check "no books in German: laid out" publish english
check "no books in German: thirty-four files and SHA256SUMS" count 35
check "no books in German: the notes do not name them" says_not 'the same three books'
fresh
run_of third monday "$SYSTEMS" "$SYSTEMS"
for s in install user developer; do file "$S/run/third/dist" "dazzle-$TAG-$s.fr.pdf" "the book $s in French"; done
check "a third language: laid out" publish third
check "a third language: forty-six files and SHA256SUMS" count 47
check "a third language: SHA256SUMS" sums_right
check "a third language: the notes name both" eval 'says "the same three books in German" && says "the same three books in the language .fr."'

# ---- 8. a release whose laying out was broken off is laid out anew
fresh
run_of broken monday "$SYSTEMS" "$SYSTEMS"
mkdir -p "$A"; echo true > "$S/gh/$TAG/prerelease"
cp "$S/run/broken/dist/$(archive_of linux-x86_64)" "$S/run/broken/dist/$(archive_of linux-x86_64).sha256" "$A/"
run_of anew tuesday "$SYSTEMS" "$SYSTEMS"
check "broken off: laid out anew" publish anew
check "broken off: the archive that hung is this run's" same anew "$(archive_of linux-x86_64)"
check "broken off: SHA256SUMS" sums_right
check "broken off: out and the newest" eval 'is prerelease false && newest 1'

# ---- 9. what cannot be
fresh
check "handed in to no release: refused" eval '! publish macs --only darwin-arm64 && said "there is no release $TAG to hand darwin-arm64 in to"'
check "a tag of another commit: refused" eval '! "$ROOT/tools/release-publish.sh" --tag 2026-01-31-7654321 --commit "$SHA" --repository "$REPO" "$S/run/green/dist" "$S/run/green/proofs" > "$S/run/publish.out" 2>&1 && said "is not of the commit 0123abc"'
run_of nothing monday "" ""
check "no system at all: refused" eval '! publish nothing --without "$SYSTEMS" && said "no system was built and proved" && [ ! -d "$S/gh/$TAG" ]'
check "a name that is no system: refused" eval '! publish green --without macos && said "is no system"'

# ---- the plan
plan() { RELEASE_DAY=2026-01-31 RELEASE_COMMIT=0123abc "$ROOT/tools/release-plan.sh" "$@" > "$S/run/plan.out" 2> "$S/run/plan.err"; }
planned() { grep -q -x -- "$1" "$S/run/plan.out"; }
legs() { [ "$(sed -n "s/^$1=//p" "$S/run/plan.out" | grep -o '"system":"[a-z0-9_-]*"' | sed 's/"system":"//; s/"//' | tr '\n' ' ')" = "$2 " ]; }
check "plan, everything: goes" plan
check "plan, everything: the release, whole, both Macs" eval 'planned "tag=$TAG" && planned whole=true && planned arm64=archive && planned intel=true && planned linux=true && planned windows=true'
check "plan, everything: six proofs" legs proofs "$SYSTEMS"
check "plan, everything: the legs" eval 'legs linux_legs "linux-x86_64 linux-aarch64" && legs windows_legs "windows-x86_64 windows-arm64"'
check "plan, the Intel Mac alone: goes" plan --only darwin-x86_64
check "plan, the Intel Mac alone: Apple silicon for its profiles" eval 'planned whole=false && planned arm64=profiles && planned intel=true && planned linux=false && planned windows=false'
check "plan, the Intel Mac alone: one proof" legs proofs darwin-x86_64
check "plan, Apple silicon alone: goes" plan --only darwin-arm64
check "plan, Apple silicon alone: its archive, no Intel" eval 'planned arm64=archive && planned intel=false'
check "plan, two systems: goes" plan --only "windows-arm64 linux-aarch64"
check "plan, two systems: their legs alone" eval 'planned arm64=no && legs linux_legs linux-aarch64 && legs windows_legs windows-arm64 && legs proofs "linux-aarch64 windows-arm64"'
check "plan, two systems: said in the order of the list" planned "systems=linux-aarch64 windows-arm64"
check "plan, a name that is no system: refused" eval '! plan --only macos && grep -q "is no system" "$S/run/plan.err"'
check "plan, the same in without: refused" eval '! plan --without darwin'
check "plan, leave for Apple silicon alone: refused" eval '! plan --without darwin-arm64 && grep -q "name both" "$S/run/plan.err"'
check "plan, leave for both Macs: goes" plan --without "darwin-x86_64 darwin-arm64"
check "plan, leave for the Intel Mac alone: goes" plan --without darwin-x86_64
check "plan, Apple silicon alone and leave for it: goes" plan --only darwin-arm64 --without darwin-arm64
fresh
check "plan, handing in to no release: refused" eval '! plan --only darwin-arm64 --publish --repository "$REPO" && grep -q "there is no release $TAG" "$S/run/plan.err"'
mkdir -p "$A"; echo false > "$S/gh/$TAG/prerelease"
check "plan, handing in to a release: goes" plan --only darwin-arm64 --publish --repository "$REPO"
if command -v python3 > /dev/null 2>&1; then
  check "plan, a matrix is one a workflow reads" eval 'plan && for m in linux_legs windows_legs proofs; do sed -n "s/^$m=//p" "$S/run/plan.out" | python3 -c "import json, sys; m = json.load(sys.stdin); assert m[\"include\"] and all(r[\"system\"] and r[\"runner\"] for r in m[\"include\"])" || exit 1; done'
else
  echo "  plan, a matrix is one a workflow reads: SKIPPED (no python3 to read it with)"
fi

if [ -n "$failed" ]; then
  printf "release-layout: FAIL — %s of %s checks:$failed\n" "$(printf "$failed" | grep -c .)" "$checks"
  exit 1
fi
echo "release-layout: PASS ($checks checks)"
