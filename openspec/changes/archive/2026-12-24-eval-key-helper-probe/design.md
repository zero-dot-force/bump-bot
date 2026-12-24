# Design: Re-mirror the eval key helper with a tool probe

## Context

The nightly eval derives its EnMaaS key from the org secret
`OPENCODE_CONFIG_CONTENT` with `.eval/lib/key-from-opencode-config.sh`, a
mirror of unbound-force/unbound-force's canonical copy. The last re-mirror
(`eval-key-helper-sync`, at `2fa2489f`) added a `command -v` preflight so a
missing bun or jq is named instead of blamed on the secret (#44). Review of
PR #196 found that the preflight still passes a tool that is on PATH but
can't run (#203), and that its message says "not installed" for a PATH
lookup (#199). Both are fixed upstream in unbound-force/unbound-force#1712,
merged as `c766838`. This change re-mirrors the helper and records it.

## Goals / Non-Goals

### Goals

- Re-mirror the helper byte for byte from the pinned upstream commit.
- Record why the preflight runs each tool, and why that can't leak the key.
- Update the key-extraction requirement to cover a tool that can't run.

### Non-Goals

- Changing what the helper extracts or what the nightly does with the key.
- Diagnosing a tool that runs `--version` but fails on the parse itself
  (see Risks).

## Decisions

**Mirror byte for byte from a pinned commit.** The helper is copied
verbatim from unbound-force/unbound-force@`c766838`; the canonical copy
lives upstream, and the header says to change it there first. Byte
identity: the git blob hash of this repo's copy equals upstream's at the
pinned commit (`99ce79cdf0c88e0a5072851d814c22cb5af577f0` on both sides).
Rollback: revert to the `2fa2489f` mirror, where a broken tool is again
misreported as a bad secret.

**Run each tool before the first suppressed parse.** `command -v` proves
only that the shell can find the tool. The preflight now also runs
`"$tool" --version` with output discarded, so a corrupt, wrong-architecture
or library-broken binary is named ("is on PATH but doesn't run") before the
parse steps, whose stderr is discarded to keep the key out of the logs.
`--version` reads no input, so the probe can't see or print the config.
Rollback: drop the probe; broken tools return to being misreported.

**Say what was checked.** A tool `command -v` can't find is reported as
"is not on PATH", since PATH lookup is what was tested. A tool installed
off PATH now gets advice that points at PATH (#199).

## Risks / Trade-offs

**A tool can pass `--version` and still fail the parse.** A bun that
starts but crashes on its JSONC parser, or a jq that runs but fails on its
program, still reaches the suppressed parse steps and is reported as a bad
config. The probe closes the common cases (no binary, a binary that can't
start) without a probe that reads input; going further would mean parsing
a known-good config in the preflight, which the mirror leaves to upstream.

**The mirror can drift.** Upstream may change its copy after `c766838`;
this repo keeps the pinned mirror until someone deliberately re-syncs.
Drift shows in the blob-hash comparison; nothing here enforces it.

## Coverage strategy

- **Byte identity** (task 1.1): blob hash
  `99ce79cdf0c88e0a5072851d814c22cb5af577f0` on both sides.
- **Tool regressions** (`scripts/test-review.sh`, task 1.2): for each of
  bun and jq, a PATH that lacks the tool yields "is not on PATH", and a
  PATH holding a stub that exits 1 yields "is on PATH but doesn't run";
  none prints the key. All four fail on the `2fa2489f` copy.
- **Pre-existing helper checks**: JSONC config read, broken config
  rejected without printing it; both still pass.
- **Static checks**: `shellcheck` over `.eval/lib/`.
