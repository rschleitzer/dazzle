#!/usr/bin/env bash
# tools/release-plan.sh — what one run of the release workflow builds: the
# name of the release of this commit, and which of the legs run.
#
#   tools/release-plan.sh [--only "<systems>"] [--without "<systems>"]
#                         [--publish --repository <owner>/<name>]
#
#   --only      build these systems alone -- no web package, no books --, to
#               try them, or with --publish to hand them in to the release
#               of this commit, which must be there then (asked with gh)
#   --without   systems a release may be laid out without: only held
#               against the list here, tools/release-publish.sh acts on it.
#               Leave for darwin-arm64 is asked with leave for
#               darwin-x86_64, whose leg borrows that leg's profiles
#
# The systems: darwin-arm64 darwin-x86_64 linux-x86_64 linux-aarch64
# windows-x86_64 windows-arm64.
#
# It writes lines name=value, as a workflow takes the outputs of a step:
#   tag            <day>-<commit>
#   whole          true -- everything; false -- the systems of --only alone
#   systems        the systems of this run
#   arm64          archive -- the leg for Apple silicon builds its archive;
#                  profiles -- it runs for its profiles alone, which the
#                  Intel Mac's leg builds with (that leg was asked for and
#                  this one was not: its archive is not handed on);
#                  no -- it does not run
#   intel          true, false: the Intel Mac's leg
#   linux          true, false, and linux_legs: the matrix of those legs
#   windows        true, false, and windows_legs
#   proofs         the matrix of the proofs: one for each system of this run
# A matrix is never empty: where no leg of a kind runs it is the whole one,
# and the job that would use it is not started.
set -eu
cd "$(dirname "$0")/.."

SYSTEMS="darwin-arm64 darwin-x86_64 linux-x86_64 linux-aarch64 windows-x86_64 windows-arm64"
ONLY=""; WITHOUT=""; PUBLISH=""; REPOSITORY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --only) ONLY="$2"; shift 2 ;;
    --without) WITHOUT="$2"; shift 2 ;;
    --repository) REPOSITORY="$2"; shift 2 ;;
    --publish) PUBLISH=1; shift ;;
    *) echo "release-plan: FAIL — what is $1?" >&2; exit 1 ;;
  esac
done
for s in $ONLY $WITHOUT; do
  case " $SYSTEMS " in *" $s "*) ;; *) echo "release-plan: FAIL — \"$s\" is no system: $SYSTEMS" >&2; exit 1 ;; esac
done

DAY="${RELEASE_DAY:-$(git log -1 --format=%cd --date=format:%Y-%m-%d)}"
COMMIT="${RELEASE_COMMIT:-$(git rev-parse --short=7 HEAD)}"
TAG="$DAY-$COMMIT"

wanted() { [ -z "$ONLY" ] || case " $ONLY " in *" $1 "*) true ;; *) false ;; esac; }

# The Intel Mac's leg builds with the profiles of the leg for Apple silicon:
# where that one does not pass, this one is not started. Leave to go without
# the one is of no use without leave for the other, and a run that learns
# so at its end has built everything for nothing.
if wanted darwin-x86_64; then
  case " $WITHOUT " in
    *" darwin-x86_64 "*) ;;
    *" darwin-arm64 "*) echo "release-plan: FAIL — without darwin-arm64 there are no profiles for darwin-x86_64 either: name both, without=\"darwin-arm64 darwin-x86_64\" (each is still laid out where it is built and proved)" >&2; exit 1 ;;
  esac
fi

# a system handed in needs a release to be handed in to
if [ -n "$ONLY" ] && [ -n "$PUBLISH" ]; then
  [ -n "$REPOSITORY" ] || { echo "release-plan: FAIL — --publish needs --repository" >&2; exit 1; }
  gh release view "$TAG" --repo "$REPOSITORY" --json isPrerelease --jq .isPrerelease > /dev/null 2>&1 \
    || { echo "release-plan: FAIL — there is no release $TAG to hand \"$ONLY\" in to: a release is laid out by a run without \"only\"" >&2; exit 1; }
fi

runner_of() {
  case "$1" in
    darwin-arm64)   echo macos-26 ;;
    darwin-x86_64)  echo macos-15-intel ;;
    linux-x86_64)   echo ubuntu-24.04 ;;
    linux-aarch64)  echo ubuntu-24.04-arm ;;
    windows-x86_64) echo windows-2025 ;;
    windows-arm64)  echo windows-11-arm ;;
  esac
}
# the LLVM a Windows leg unpacks: the installer of its processor
installer_of() { case "$1" in windows-x86_64) echo LLVM-21.1.8-win64.exe ;; windows-arm64) echo LLVM-21.1.8-woa64.exe ;; esac; }

row() { # one leg of a matrix
  case "$1" in
    windows-*) printf '{"system":"%s","arch":"%s","runner":"%s","installer":"%s"}' "$1" "${1#windows-}" "$(runner_of "$1")" "$(installer_of "$1")" ;;
    *)         printf '{"system":"%s","runner":"%s"}' "$1" "$(runner_of "$1")" ;;
  esac
}
matrix() { # the legs among the systems given that this run builds; all of them where it builds none
  local rows="" all="" s
  for s in "$@"; do
    all="$all${all:+,}$(row "$s")"
    if wanted "$s"; then rows="$rows${rows:+,}$(row "$s")"; fi
  done
  printf '{"include":[%s]}' "${rows:-$all}"
}
any() { local s; for s in "$@"; do if wanted "$s"; then echo true; return; fi; done; echo false; }

systems=""
for s in $SYSTEMS; do if wanted "$s"; then systems="$systems${systems:+ }$s"; fi; done

arm64=no
if wanted darwin-arm64; then arm64=archive; elif wanted darwin-x86_64; then arm64=profiles; fi

echo "tag=$TAG"
if [ -z "$ONLY" ]; then echo "whole=true"; else echo "whole=false"; fi
echo "systems=$systems"
echo "arm64=$arm64"
echo "intel=$(any darwin-x86_64)"
echo "linux=$(any linux-x86_64 linux-aarch64)"
echo "linux_legs=$(matrix linux-x86_64 linux-aarch64)"
echo "windows=$(any windows-x86_64 windows-arm64)"
echo "windows_legs=$(matrix windows-x86_64 windows-arm64)"
# shellcheck disable=SC2086
echo "proofs=$(matrix $SYSTEMS)"
