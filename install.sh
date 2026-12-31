#!/bin/sh
# dazzle installer for macOS and Linux -- https://github.com/rschleitzer/dazzle
#
#   curl -fsSL https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.sh | sh
#
# Puts the programs of a release -- dazzle, onsgmls and dssslls, built and
# ready to run -- under one directory of yours, ~/.dazzle, and says the line
# that puts them on your PATH. Nothing is built, nothing asks for a password,
# and nothing is written outside your home directory: not even a temporary
# file (the download is unpacked inside ~/.dazzle and moved into place).
#
#   ~/.dazzle/bin/dazzle       the engine
#   ~/.dazzle/bin/onsgmls      the parser
#   ~/.dazzle/bin/dssslls      the language server for DSSSL stylesheets
#   ~/.dazzle/xml.dcl          the SGML declaration for XML
#   ~/.dazzle/dsssl/           the catalog and the DTDs that read a stylesheet
#   ~/.dazzle/LICENSE, VERSION, README.txt
#
# The programs are handed out for
#   macOS 26 on Apple silicon,
#   Linux with glibc 2.34 or newer (RHEL 9, Debian 12, Ubuntu 22.04 ...),
#   on x86-64 and arm64.
# On another system, build them: the README says how. For a Mac with an Intel
# processor the release 2026-12-29-8252935 was the last with programs; this
# script says so there, and installs it where it is named (--version).
#
# Options -- behind `sh -s --` when the script is piped, or in the environment:
#   --version <tag>     that release (2026-12-24-0123abc) and not the newest
#                                                           DAZZLE_VERSION
#   --prefix <dir>      another directory than ~/.dazzle    DAZZLE_PREFIX
#   --from <where>      take the archive from a directory of this machine --
#                       one you downloaded yourself -- or from another
#                       address than GitHub's               DAZZLE_INSTALL_BASE
#   --uninstall         remove what this script installed   DAZZLE_UNINSTALL=1
#   --help              say these options, and do nothing
#
# --uninstall takes away the files this script laid into the directory, and
# the directory if nothing else is in it. Under the directory it lays into
# without --prefix it also takes ~/.cache/dazzle, where the engine keeps the
# catalog it carries; with --prefix that is left alone -- it is every
# dazzle's of this user, not that installation's.
#
#   curl -fsSL https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.sh | sh -s -- --uninstall
#
# What is checked: the archive against the SHA-256 published beside it,
# before it is unpacked; and that the engine starts on this machine, before
# anything installed earlier is replaced. A run that fails leaves what was
# there as it was.
#
# The programs are not signed. A file this script fetches carries no mark of
# having come from the network, so macOS starts the programs without asking;
# an archive you downloaded with a browser does carry it, and handed to this
# script with --from the mark is taken off the files it unpacks -- you have
# then decided to trust the checksum and this repository, for nobody else
# vouches for the programs.

set -u

say() { printf 'dazzle-install: %s\n' "$*"; }
fail() { printf 'dazzle-install: error: %s\n' "$*" >&2; exit 1; }

REPOSITORY="https://github.com/rschleitzer/dazzle"
PROGRAMS="dazzle onsgmls dssslls"
LAST_INTEL="2026-12-29-8252935"     # the last release with programs for Macs with an Intel processor

# fetch <url> <file>
fetch() {
  if command -v curl > /dev/null 2>&1; then
    # (there are curls that say 0 of a file that is not there when they
    # were told to try again: what came is asked too)
    curl -fsSL --retry 3 -o "$2" "$1" && [ -s "$2" ]
  elif command -v wget > /dev/null 2>&1; then
    wget -q -O "$2" "$1"
  else
    fail "neither curl nor wget is here to fetch with"
  fi
}

# the tag of the newest release: where .../releases/latest leads to
latest() {
  where=""
  if command -v curl > /dev/null 2>&1; then
    where="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "$REPOSITORY/releases/latest" 2> /dev/null || true)"
  elif command -v wget > /dev/null 2>&1; then
    where="$(wget -q -S --spider --max-redirect=0 "$REPOSITORY/releases/latest" 2>&1 | sed -n 's/^ *[Ll]ocation: *//p' | tr -d '\r' | tail -1)"
  fi
  case "$where" in
    */releases/tag/*) printf '%s\n' "${where##*/}" ;;
    *) return 1 ;;
  esac
}

# the SHA-256 of a file, as sixty-four small letters
sha256() {
  if command -v sha256sum > /dev/null 2>&1; then
    sha256sum "$1" | cut -d ' ' -f 1
  elif command -v shasum > /dev/null 2>&1; then
    shasum -a 256 "$1" | cut -d ' ' -f 1
  elif command -v openssl > /dev/null 2>&1; then
    openssl dgst -sha256 "$1" | sed 's/^.* //'
  else
    return 1
  fi
}

# the system as the archives name it
system() {
  case "$(uname -s)" in
    Darwin) os=darwin ;;
    Linux)  os=linux ;;
    *) fail "the programs are handed out for macOS and Linux (and for Windows, by install.ps1); this is $(uname -s). The README says how to build them." ;;
  esac
  case "$(uname -m)" in
    arm64|aarch64) arch=arm64 ;;
    x86_64|amd64)  arch=x86_64 ;;
    *) fail "the programs are handed out for x86-64 and arm64; this is $(uname -m). The README says how to build them." ;;
  esac
  # a shell that runs translated on Apple silicon says x86_64: the machine
  # itself is asked
  if [ "$os" = darwin ] && [ "$arch" = x86_64 ] && [ "$(sysctl -n hw.optional.arm64 2> /dev/null || echo 0)" = 1 ]; then
    arch=arm64
  fi
  [ "$os" = linux ] && [ "$arch" = arm64 ] && arch=aarch64
  printf '%s-%s\n' "$os" "$arch"
}

# what the installed files are, for both ways
remove_installed() { # <prefix>
  for p in $PROGRAMS; do rm -f "$1/bin/$p"; done
  rm -f "$1/xml.dcl" "$1/LICENSE" "$1/VERSION" "$1/README.txt"
  for f in catalog dsssl.dtd style-sheet.dtd fot.dtd builtins.dsl; do rm -f "$1/dsssl/$f"; done
  rmdir "$1/dsssl" 2> /dev/null || true
  rmdir "$1/bin" 2> /dev/null || true
}

# what --help says: it stands here and not only at the head, which a script
# that came through a pipe cannot read
usage() {
  cat <<'USAGE'
dazzle installer for macOS and Linux -- https://github.com/rschleitzer/dazzle

  curl -fsSL https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.sh | sh
  curl -fsSL https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.sh | sh -s -- <options>
  sh install.sh <options>

Puts dazzle, onsgmls and dssslls of a release under ~/.dazzle and says the
line that puts ~/.dazzle/bin on your PATH. Nothing is built, no password is
asked for, nothing is written outside your home directory.

  --version <tag>   that release (2026-12-24-0123abc), not the newest
  --prefix <dir>    another directory than ~/.dazzle
  --from <where>    take the archive from a directory of this machine, or
                    from another address than GitHub's
  --uninstall       remove what this script installed; without --prefix
                    also ~/.cache/dazzle, the engine's catalog
  --help            say this, and do nothing

In the environment: DAZZLE_VERSION, DAZZLE_PREFIX, DAZZLE_INSTALL_BASE,
DAZZLE_UNINSTALL=1.

For macOS 26 on Apple silicon, and Linux with glibc 2.34 or newer on x86-64
and arm64. The programs are not signed; the README says what that means.
USAGE
}

uninstall() { # <prefix> <1 where it is the directory of an installation without --prefix>
  if [ ! -f "$1/VERSION" ] || ! grep -q '^dazzle ' "$1/VERSION" 2> /dev/null; then
    fail "no dazzle is installed in $1 (there is no VERSION file of it there)"
  fi
  remove_installed "$1"
  rm -rf "$1"/.install.*
  if rmdir "$1" 2> /dev/null; then
    say "removed $1"
  else
    say "removed dazzle from $1; what else lies there was left"
  fi
  # what the engine laid out for itself at its first run: the catalog and
  # the DTDs that read a stylesheet. It is one for every dazzle of this
  # user, so it goes with the installation at the usual place and no other.
  if [ -d "$HOME/.cache/dazzle" ]; then
    if [ "$2" = 1 ]; then
      rm -rf "$HOME/.cache/dazzle"
      say "removed $HOME/.cache/dazzle, where the engine kept its catalog"
    else
      say "left $HOME/.cache/dazzle, the engine's catalog: another dazzle of yours may use it"
    fi
  fi
  say "if a line of your shell's profile puts $1/bin on the PATH, take it out"
}

main() {
  prefix="${DAZZLE_PREFIX:-}"
  version="${DAZZLE_VERSION:-}"
  base="${DAZZLE_INSTALL_BASE:-}"
  remove="${DAZZLE_UNINSTALL:-0}"
  while [ $# -gt 0 ]; do
    case "$1" in
      --version)   [ $# -ge 2 ] || fail "--version wants a release's tag"; version="$2"; shift 2 ;;
      --prefix)    [ $# -ge 2 ] || fail "--prefix wants a directory"; prefix="$2"; shift 2 ;;
      --from)      [ $# -ge 2 ] || fail "--from wants a directory or an address"; base="$2"; shift 2 ;;
      --uninstall) remove=1; shift ;;
      -h|--help)   usage; exit 0 ;;
      *) fail "no such option: $1 (--version <tag>, --prefix <dir>, --from <where>, --uninstall)" ;;
    esac
  done
  [ -n "${HOME:-}" ] || fail "HOME is not set"
  usual=0
  [ -n "$prefix" ] || { prefix="$HOME/.dazzle"; usual=1; }
  case "$prefix" in /*) ;; *) prefix="$PWD/$prefix" ;; esac
  [ "$prefix" = "$HOME/.dazzle" ] && usual=1

  if [ "$remove" = 1 ]; then
    uninstall "$prefix" "$usual"
    exit 0
  fi

  sys="$(system)" || exit 1
  local_base=0
  if [ -n "$base" ] && [ -d "$base" ]; then
    local_base=1
    base="$(cd "$base" && pwd)"
  fi
  [ -n "$base" ] || base="$REPOSITORY/releases/download"

  # No release after LAST_INTEL has programs for a Mac with an Intel
  # processor. Whoever names a release, or a directory an archive lies in, is
  # taken at their word.
  if [ "$sys" = darwin-x86_64 ] && [ -z "$version" ] && [ "$local_base" = 0 ]; then
    fail "there are no programs for Macs with an Intel processor any more. The last release that has them is $LAST_INTEL; this installs it:
  curl -fsSL https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.sh | sh -s -- --version $LAST_INTEL"
  fi

  # which release
  if [ -z "$version" ]; then
    if [ "$local_base" = 1 ]; then
      # the newest archive for this system that lies there
      one="$(ls "$base" | grep "^dazzle-[0-9][0-9]*-[0-9][0-9]-[0-9][0-9]-[0-9a-f][0-9a-f]*-$sys\.tar\.gz\$" | sort | tail -1)"
      [ -n "$one" ] || fail "no archive for $sys lies in $base"
      version=${one#dazzle-}
      version=${version%-$sys.tar.gz}
    else
      version="$(latest)" || fail "cannot read which release is the newest ($REPOSITORY/releases/latest) -- name one with --version"
    fi
  fi
  archive="dazzle-$version-$sys.tar.gz"

  for tool in tar gzip; do
    command -v "$tool" > /dev/null 2>&1 || fail "$tool is not here to unpack the archive with"
  done

  # everything is made inside the prefix: nothing of this run lies elsewhere,
  # and a run that fails leaves no directory it made
  mkdir -p "$prefix" || fail "cannot make $prefix"
  work="$prefix/.install.$$"
  rm -rf "$work"
  mkdir "$work" || fail "cannot write into $prefix"
  trap 'rm -rf "$work"; rmdir "$prefix" 2> /dev/null' EXIT
  trap 'rm -rf "$work"; rmdir "$prefix" 2> /dev/null; exit 1' INT TERM HUP

  if [ "$local_base" = 1 ]; then
    [ -f "$base/$archive" ] || fail "no $archive in $base"
    cp "$base/$archive" "$work/$archive"
    [ -f "$base/$archive.sha256" ] && cp "$base/$archive.sha256" "$work/$archive.sha256"
  else
    say "fetching $base/$version/$archive"
    fetch "$base/$version/$archive" "$work/$archive" \
      || fail "could not fetch $archive -- is there a release $version, and has it an archive for $sys? ($REPOSITORY/releases; --version names another release)"
    fetch "$base/$version/$archive.sha256" "$work/$archive.sha256" 2> /dev/null || rm -f "$work/$archive.sha256"
  fi

  # the checksum published beside the archive, before anything is unpacked
  [ -f "$work/$archive.sha256" ] || fail "no checksum beside $archive: it is not installed unchecked"
  want="$(sed -n '1s/[^0-9a-fA-F].*//p' "$work/$archive.sha256" | tr 'A-F' 'a-f')"
  got="$(sha256 "$work/$archive")" || fail "nothing here computes a SHA-256 (sha256sum, shasum or openssl)"
  [ ${#want} = 64 ] || fail "$archive.sha256 holds no SHA-256"
  [ "$got" = "$want" ] || fail "the checksum of $archive is not the one published beside it: the download is damaged, or not what was released"

  tar -xzf "$work/$archive" -C "$work" || fail "$archive did not unpack"
  from="$work/dazzle-$version-$sys"
  [ -d "$from" ] && [ -f "$from/dazzle" ] || fail "$archive is not laid out as a release of dazzle is"

  # an archive that came through a browser carries the mark of it, and macOS
  # would refuse the programs for it
  if [ "$(uname -s)" = Darwin ] && command -v xattr > /dev/null 2>&1; then
    xattr -dr com.apple.quarantine "$from" 2> /dev/null || true
  fi

  # the engine starts here, or nothing is installed
  chmod 755 "$from/dazzle"
  said="$("$from/dazzle" -v < /dev/null 2>&1 | sed -n '1s/.*:I: //p')"
  case "$said" in
    *version*) ;;
    *) case "$sys" in
         linux-*) fail "the engine of $archive does not start on this machine. It needs glibc 2.34 or newer (this is: $(ldd --version 2>&1 | head -1)). The README says how to build it." ;;
         darwin-x86_64) fail "the engine of $archive does not start on this machine. It is built for macOS 15 and newer on Intel (this is: $(sw_vers -productVersion 2> /dev/null || uname -r)). The README says how to build it." ;;
         *)       fail "the engine of $archive does not start on this machine. It is built for macOS 26 on Apple silicon (this is: $(sw_vers -productVersion 2> /dev/null || uname -r)). The README says how to build it." ;;
       esac ;;
  esac

  # into place: each file under a name of its own first, then renamed
  mkdir -p "$prefix/bin"
  installed=""
  for p in $PROGRAMS; do
    if [ -f "$from/$p" ]; then
      chmod 755 "$from/$p"
      mv -f "$from/$p" "$prefix/bin/$p" || fail "cannot write $prefix/bin/$p"
      installed="$installed $p"
    else
      # a release from before the program was in the archives
      rm -f "$prefix/bin/$p"
      say "this release has no $p"
    fi
  done
  for f in xml.dcl LICENSE VERSION README.txt; do
    if [ -f "$from/$f" ]; then mv -f "$from/$f" "$prefix/$f"; else rm -f "$prefix/$f"; fi
  done
  if [ -d "$from/dsssl" ]; then
    rm -rf "$prefix/dsssl"
    mv "$from/dsssl" "$prefix/dsssl"
  fi
  rm -rf "$work"
  trap - EXIT

  say "installed$installed into $prefix/bin"
  say "$said"
  case ":${PATH:-}:" in
    *":$prefix/bin:"*) ;;
    *)
      line="export PATH=\"$prefix/bin:\$PATH\""
      profile="$HOME/.profile"
      case "${SHELL:-}" in
        */zsh)  profile="$HOME/.zshrc" ;;
        */bash) profile="$HOME/.bashrc" ;;
        */fish) profile="$HOME/.config/fish/config.fish"; line="fish_add_path \"$prefix/bin\"" ;;
      esac
      say "$prefix/bin is not on your PATH. This line puts it there; add it to $profile:"
      printf '\n    %s\n\n' "$line"
      ;;
  esac
  if [ -f "$prefix/xml.dcl" ]; then
    say "the SGML declaration for XML lies at $prefix/xml.dcl -- name it before an XML document:"
    printf '\n    dazzle -t pdf -o out.pdf -d style.dsl %s document.xml\n\n' "$prefix/xml.dcl"
  fi
  say "to see that the engine is found: dazzle --help  (dazzle -v says its version)"
  if [ "$usual" = 1 ]; then
    say "to remove it all again: sh install.sh --uninstall  (or the line above with \`| sh -s -- --uninstall\`)"
  else
    say "to remove it all again: sh install.sh --prefix \"$prefix\" --uninstall"
  fi
}

main "$@"
