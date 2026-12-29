#!/usr/bin/env bash
# tools/release-publish.sh — lays a release out on GitHub: the files the
# other scripts made, of the systems only what was proved.
#
#   tools/release-publish.sh --tag <day>-<commit> --commit <sha> --repository <owner>/<name>
#                            [--only "<systems>"] [--without "<systems>"] <dist> <proofs>
#
#   <dist>      what was made, each file with its checksum beside it: the
#               archives of tools/release.sh, the packages of
#               tools/release-vsix.sh, and of a whole run the web package
#               and the three books of The dazzle Book, in English and in
#               every other language they were set in (tools/release-book.sh)
#   <proofs>    a file proved-<system> for each archive that was installed
#               and used on a machine that built nothing
#               (tests/release/proof.mjs): the line of that archive's
#               checksum
#   --without   systems the release may be laid out without, where one was
#               not built and proved; the release says which it has not
#   --only      hand these systems in to the release that is there, and
#               nothing else: no web package, no books
#
# What it needs: gh, with a token that may write the repository's releases
# (GH_TOKEN), and sha256sum or shasum.
#
# The rules:
#   - A system is laid out when its archive is the one a proof installed,
#     and then with the extension's package for it. One that is not stops
#     the script before anything is written, unless --without names it.
#   - A whole run lays out the web package, the three books and the
#     extension's package without a program as well; without those,
#     nothing. The books in another language -- dazzle-<release>-user.de.pdf
#     -- are laid out where the run made them, and then all three of that
#     language or nothing.
#   - A release is made as a prerelease and stays one while files are hung
#     on it. A release that is out is only added to: a file that hangs on
#     it is never replaced, whatever this run made of that name. So a
#     system is handed in by a run with --only, by the failed jobs of the
#     run that laid the release out run again, or by a whole run made anew.
#   - SHA256SUMS is written from what hangs on the release afterwards:
#     every file is fetched back and held against the checksum beside it.
#   - So are the notes: they name the systems the release has, and those
#     it has not yet.
#   - A release laid out by a whole run becomes the newest, the one the
#     installation scripts find. One that systems are handed in to stays
#     what it was.
set -eu

SYSTEMS="darwin-arm64 darwin-x86_64 linux-x86_64 linux-aarch64 windows-x86_64 windows-arm64"
# the books of the set, by what the xml:id of each has behind "book-"
# (tools/release-book.sh has the same list, and refuses a book of the set
# that is not in it)
BOOKS="install user developer"
TAG=""; SHA=""; REPO=""; ONLY=""; WITHOUT=""; DIST=""; PROOFS=""
while [ $# -gt 0 ]; do
  case "$1" in
    --tag) TAG="$2"; shift 2 ;;
    --commit) SHA="$2"; shift 2 ;;
    --repository) REPO="$2"; shift 2 ;;
    --only) ONLY="$2"; shift 2 ;;
    --without) WITHOUT="$2"; shift 2 ;;
    -*) echo "release-publish: FAIL — what is $1?"; exit 1 ;;
    *) if [ -z "$DIST" ]; then DIST="$1"; else PROOFS="$1"; fi; shift ;;
  esac
done
fail() { echo "release-publish: FAIL — $*"; exit 1; }
[ -n "$TAG" ] && [ -n "$SHA" ] && [ -n "$REPO" ] && [ -n "$DIST" ] && [ -n "$PROOFS" ] \
  || fail "usage: tools/release-publish.sh --tag <day>-<commit> --commit <sha> --repository <owner>/<name> [--only \"<systems>\"] [--without \"<systems>\"] <dist> <proofs>"
[ -d "$DIST" ] || fail "no directory $DIST"
[ -d "$PROOFS" ] || mkdir -p "$PROOFS"
DIST="$(cd "$DIST" && pwd)"; PROOFS="$(cd "$PROOFS" && pwd)"
for s in $ONLY $WITHOUT; do
  case " $SYSTEMS " in *" $s "*) ;; *) fail "\"$s\" is no system: $SYSTEMS" ;; esac
done
short="$(printf '%s' "$SHA" | cut -c1-7)"
case "$TAG" in *"-$short") ;; *) fail "the release $TAG is not of the commit $short" ;; esac
command -v gh > /dev/null 2>&1 || fail "no gh"

W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
UP="$W/up"; HAD="$W/had"; HUNG="$W/hung"
mkdir -p "$UP" "$HUNG"

sum() { if command -v sha256sum > /dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -c1-64; }
said() { sed -n '1s/[^0-9a-fA-F].*//p' "$1" | tr 'A-F' 'a-f'; }    # the checksum a file beside another says
fits() { [ -f "$1" ] && [ -f "$1.sha256" ] && [ "$(sum "$1")" = "$(said "$1.sha256")" ]; }
take() { # a file of this run, held against the checksum beside it
  [ -n "$1" ] && [ -f "$DIST/$1" ] || return 1
  fits "$DIST/$1" || fail "$1 is not the file its checksum was made of"
  cp "$DIST/$1" "$DIST/$1.sha256" "$UP/"
}
archive_of() { case "$1" in windows-*) echo "dazzle-$TAG-$1.zip" ;; *) echo "dazzle-$TAG-$1.tar.gz" ;; esac; }
books() { for book in $BOOKS; do printf '%s\n' "dazzle-$TAG-$book${1:+.$1}.pdf"; done; }    # in English, or in the language $1
# names on standard input: the other languages there is a book in. The books
# are named above, the languages are found, so none is in a list
languages() {
  local names; names="$(cat)"
  for book in $BOOKS; do printf '%s\n' "$names" | sed -n "s/^dazzle-$TAG-$book\.\([a-z][a-z]*\)\.pdf\$/\1/p"; done | sort -u
}
# what Visual Studio Code calls the system (tools/release-vsix.sh)
target_of() {
  case "$1" in
    darwin-arm64) echo darwin-arm64 ;; darwin-x86_64) echo darwin-x64 ;;
    linux-x86_64) echo linux-x64 ;;    linux-aarch64) echo linux-arm64 ;;
    windows-x86_64) echo win32-x64 ;;  windows-arm64) echo win32-arm64 ;;
  esac
}
package_in() { # names on standard input: the extension's package for the system $1, or the one without a program
  if [ -n "$1" ]; then grep -E "^dsssl-.+-$(target_of "$1")\.vsix\$" | sort | tail -1
  else grep -E '^dsssl-.+\.vsix$' | grep -v -E -- '-(darwin|linux|win32)-(x64|arm64)\.vsix$' | sort | tail -1; fi
}
proved() { # the archive of the system that lies here is the one a proof installed
  local a; a="$(archive_of "$1")"
  [ -f "$PROOFS/proved-$1" ] && [ -f "$DIST/$a.sha256" ] || return 1
  [ "$(said "$DIST/$a.sha256")" = "$(tr -d '\r' < "$PROOFS/proved-$1" | sed -n "s/^\\([0-9a-fA-F]\\{64\\}\\)  *$a\$/\\1/p" | tr 'A-F' 'a-f' | head -1)" ]
}
named() { case " $1 " in *" $2 "*) true ;; *) false ;; esac; }

# ---- what is laid out: of the systems only what was proved
echo "release-publish: $TAG${ONLY:+, handing in $ONLY}"
for system in ${ONLY:-$SYSTEMS}; do
  if proved "$system"; then
    take "$(archive_of "$system")" || fail "no $(archive_of "$system")"
    package="$(ls "$DIST" | package_in "$system" || true)"
    take "$package" || fail "$system was built and proved, and the extension's package for it is not here"
    echo "  $system: built and proved"
  elif named "$WITHOUT" "$system"; then
    echo "::warning::$system is not laid out: it was not built and proved, and the release may be without it (handed in later: run the failed jobs again, or dispatch with only=$system at the tag $TAG)"
  else
    fail "$system was not built and proved: nothing is laid out (run the failed jobs again; or dispatch with without=$system)"
  fi
done
if [ -z "$ONLY" ]; then
  for one in "dazzle-$TAG-web.tar.gz" $(books) "$(ls "$DIST" | package_in "" || true)"; do
    take "$one" || fail "${one:-the package of the extension without a program} is not here"
  done
  for language in $(ls "$DIST" | languages); do
    for one in $(books "$language"); do
      take "$one" || fail "$one is not here, and other books in \"$language\" are"
    done
    echo "  the books in \"$language\""
  done
  ls "$UP" | grep -E "^dazzle-$TAG-(darwin|linux|windows)-" > /dev/null || fail "no system was built and proved: nothing is laid out"
fi

# ---- the release: none, being laid out (a prerelease), or out
state=none
if pre="$(gh release view "$TAG" --repo "$REPO" --json isPrerelease --jq .isPrerelease 2> /dev/null)"; then
  if [ "$pre" = true ]; then state=open; else state=out; fi
fi
if [ "$state" = none ]; then
  [ -z "$ONLY" ] || fail "there is no release $TAG to hand $ONLY in to"
  gh release create "$TAG" --repo "$REPO" --target "$SHA" --prerelease --title "dazzle $TAG" --notes "Being laid out."
  state=new
fi
hanging() { gh release view "$TAG" --repo "$REPO" --json assets --jq '.assets[].name'; }

# a file that hangs on a release that is out stays as it is
if [ "$state" = out ]; then
  hanging > "$W/names"
  if grep '\.sha256$' "$W/names" > /dev/null; then
    gh release download "$TAG" --repo "$REPO" --pattern '*.sha256' --dir "$HUNG"
  fi
  for f in $(ls "$UP" | grep -v '\.sha256$'); do
    grep -x -F "$f" "$W/names" > /dev/null && [ -f "$HUNG/$f.sha256" ] || continue
    if [ "$(said "$HUNG/$f.sha256")" = "$(said "$UP/$f.sha256")" ]; then
      echo "  $f hangs on the release"
    else
      echo "::warning::$f hangs on the release and is another file than this run made: the one that hangs stays"
    fi
    rm -f "$UP/$f" "$UP/$f.sha256"
  done
fi
if [ -n "$(ls "$UP")" ]; then
  ( cd "$UP" && ls -l && gh release upload "$TAG" ./* --repo "$REPO" --clobber )
else
  echo "release-publish: nothing of this run is new to the release"
fi

# ---- what hangs on it now, fetched back: every file against the checksum
# beside it, and SHA256SUMS over all of them
mkdir -p "$HAD"
gh release download "$TAG" --repo "$REPO" --dir "$HAD"
rm -f "$HAD/SHA256SUMS"
: > "$W/SHA256SUMS"
for f in $(cd "$HAD" && LC_ALL=C ls); do
  case "$f" in
    *.sha256) [ -f "$HAD/${f%.sha256}" ] || fail "$f hangs on the release without its file" ;;
    *) fits "$HAD/$f" || fail "$f hangs on the release without the checksum that fits it"
       printf '%s  %s\n' "$(sum "$HAD/$f")" "$f" >> "$W/SHA256SUMS" ;;
  esac
done
( cd "$HAD" && LC_ALL=C ls ) | grep -v '\.sha256$' > "$W/names" || true
has=""; lacks=""
for system in $SYSTEMS; do
  package="$(package_in "$system" < "$W/names" || true)"
  if grep -x -F "$(archive_of "$system")" "$W/names" > /dev/null; then
    [ -n "$package" ] || fail "the release has the archive for $system and not the extension's package for it"
    has="$has \`$system\`,"
  else
    [ -z "$package" ] || fail "the release has the extension's package for $system and not the archive"
    lacks="$lacks \`$system\`,"
  fi
done
has="${has%,}"; has="${has# }"; lacks="${lacks%,}"
[ -n "$has" ] || fail "the release has no system"
for one in "dazzle-$TAG-web.tar.gz" $(books); do
  grep -x -F "$one" "$W/names" > /dev/null || fail "the release has no $one"
done
others="$(languages < "$W/names")"
for language in $others; do
  for one in $(books "$language"); do
    grep -x -F "$one" "$W/names" > /dev/null || fail "the release has no $one, and other books in \"$language\""
  done
done
[ -n "$(package_in "" < "$W/names" || true)" ] || fail "the release has no package of the extension without a program"
cat "$W/SHA256SUMS"
( cd "$W" && gh release upload "$TAG" SHA256SUMS --repo "$REPO" --clobber )

# ---- what it says: written from what hangs on it, so a system handed in
# is named from then on
{
  echo "dazzle, onsgmls and dssslls -- the engine, the parser and the language server for DSSSL -- ready to run, with nothing to build."
  echo
  echo "**macOS and Linux**"
  echo
  echo '```sh'
  echo "curl -fsSL https://raw.githubusercontent.com/$REPO/main/install.sh | sh"
  echo '```'
  echo
  echo "**Windows**"
  echo
  echo '```powershell'
  echo "irm https://raw.githubusercontent.com/$REPO/main/install.ps1 | iex"
  echo '```'
  echo
  echo "Both put the programs under one directory of your own, ask for no administrator rights, check the archive against its checksum, and take it all away again on request; \`--version $TAG\` (\`DAZZLE_VERSION\` on Windows) asks for this release. The programs are not signed: the book Installation says what that means, and the README under \"Install\"."
  if [ -n "$lacks" ]; then
    echo
    echo "**Not in this release yet:**$lacks. It was not built and proved when the release was laid out -- most often no machine to build it on was to be had -- and is handed in. Until then the installation script finds no archive for that system here: \`--version <the release before>\` takes an older one, and the README says how the programs are built from the sources."
  fi
  echo
  echo "- \`dazzle-$TAG-<system>\`: the three programs for one system ($has), with the licence, \`xml.dcl\` and the catalog and DTDs that read a stylesheet. \`dazzle -v < /dev/null\` says this build's day and commit (without the redirection it goes on to read a document)."
  echo "- \`dazzle-$TAG-web.tar.gz\`: the programs as WebAssembly, with the modules that keep them in a web page; its README says how a page takes them in."
  echo "- \`dsssl-<version>-<target>.vsix\`: the extension for Visual Studio Code with the programs of one system in it (\`code --install-extension <file>\`); \`dsssl-<version>.vsix\` has none and starts those on the PATH."
  echo "- \`dazzle-$TAG-install.pdf\`, \`dazzle-$TAG-user.pdf\`, \`dazzle-$TAG-developer.pdf\`: The dazzle Book, its three books -- Installation, the User's Guide, the Developer's Guide --, each set by this engine on Linux, in the Liberation fonts."
  for language in $others; do
    case "$language" in de) in="in German" ;; *) in="in the language \`$language\`" ;; esac
    echo "- $(books "$language" | sed 's/.*/`&`/' | tr '\n' ',' | sed 's/,$//; s/,/, /g'): the same three books $in."
  done
  echo "- \`SHA256SUMS\`: the checksums of all of them."
} > "$W/notes.md"
gh release edit "$TAG" --repo "$REPO" --notes-file "$W/notes.md"

# ---- a release this run laid out is the newest from here on
if [ -z "$ONLY" ] && [ "$state" != out ]; then
  gh release edit "$TAG" --repo "$REPO" --prerelease=false --latest
  echo "release-publish: OK — $TAG is out${lacks:+, without$lacks}"
elif [ "$state" = out ]; then
  echo "release-publish: OK — $TAG has$( [ -n "$lacks" ] && echo " all but$lacks" || echo " every system" )"
else
  echo "release-publish: OK — handed in; $TAG is still marked as being laid out, and a whole run makes it the newest"
fi
