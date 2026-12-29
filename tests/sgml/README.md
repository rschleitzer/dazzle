# tests/sgml — the dazzle/OpenSP corpus oracle

The survival gate for the OpenSP port. Replays a
frozen corpus of SGML/XML documents against a configurable onsgmls-compatible
binary and diffs ESIS output + exit code against golden snapshots taken from
the reference `onsgmls`. `run.sh` prints the running counter

    N of M models ESIS-identical

which gates every change: run against the Scaly `onsgmls` it must report M
of M. Run against the reference `onsgmls` it reports all of four fewer, and
names the four: the entries `synth-bctf-unknown`, `synth-cli-error-limit-bad`,
`synth-encoding-unknown` and `synth-warn-unknown` hold what the port's
program does on purpose where a command is wrong (`OWN=1` in their
manifests, with the reason above it; the top README has the rule), and the
reference is not measured by them. Every other golden is the reference's.

## Two tiers

The corpus is split by **origin**, not by size:

- **`corpus/` — committed, public.** The Scaly compiler's own SGML — its
  grammar `scaly.sgm` and its four literate test suites, real minimization
  stress cases, kept here as FROZEN copies inside the entries `scaly` and
  `expressions` since the corpus moved out of that project's tree
  (2026-10-05) — and hand-written synthetic SGML fixtures (`synth-*`) exercising
  SGML-only features — omitted tags, unquoted attributes, marked sections,
  entities — that a plain XML parser would miss. A fresh checkout runs exactly
  these.

- **`corpus-private/` — optional, never committed.** Further documents of
  your own, in the same entry layout: a directory with a `manifest` and the
  goldens blessed from the reference `onsgmls`. A manifest's `WORKDIR` may be
  absolute, so a document can be parsed where it lives and nothing is copied
  here. The tier carries its own `expected-models`.

## Running

    tests/sgml/run.sh                     # replay all present tiers (default binary: onsgmls)
    tests/sgml/run.sh --filter 'synth-*'  # only matching entries
    tests/sgml/run.sh /path/to/scaly-onsgmls   # against the port
    tests/sgml/run.sh --bless [binary]    # (re)generate goldens for corpus/ from the REFERENCE's binary

`--bless` refuses the port's own program (status 2, nothing written): an
expected result is the reference's, and the two programs say the same
version, so the driver tells them apart by what they are made of. It leaves
the entries that say `OWN=1` as they are; those are recorded with
`--bless-own <the port's program>`, which records no other entry and refuses
the reference's program. A new entry is recorded alone, with `--filter`.

A fresh checkout only has `corpus/`; `run.sh` simply reports the
public count.

### The discovery gate

`run.sh` also checks HOW MANY models it found, against `expected-models`
(committed for the public tier, the private one's inside it), and fails on **any** difference — fewer *or* more. Growing
the corpus therefore means editing that file, deliberately, in the same commit.

The reason is a failure this suite could not previously report: `N of M
ESIS-identical` says nothing about `M`. A renamed directory, a manifest that lost
its `DOC`, an unfetched private tier — and the run prints `366 of 366` with exit 0
while a hundred models have silently stopped running. The counterpart failure is
just as quiet: on 2026-08-05 the port broke seven models and the number 469/469
kept being quoted from memory (nine places) while the suite
was reporting 462 and exiting 1. Whoever cites a corpus run as a gate cites the
number the run PRINTED.

`--filter` skips the gate — a filtered run is a selection, not a corpus.

## Notes

- **Exit codes are part of the oracle.** A document may exit non-zero under
  `onsgmls` (validation diagnostics, or a fragment parsed outside its including
  document). The gate reproduces `onsgmls` *exactly* — its errors and exit
  codes included — so a matching exit 1 is a pass, not a failure.
- **Manifest format** (each entry dir has one; sourced by `run.sh`):
  `DOC` (required), `BASE=repo|entry`, `WORKDIR=<abs>` (overrides BASE),
  `SP_ENV="K=V …"`, `EXTRA_ARGS="…"`. See `run.sh` header for details.
- ESIS is path-free, so byte-identity across machines holds. The messages
  are compared too (`expected.err`), with the name the program was started
  under taken out of each line: an entry passes when its ESIS, its status and
  its messages are the recorded ones.
