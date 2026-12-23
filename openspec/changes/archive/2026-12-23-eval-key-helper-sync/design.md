# Design: Re-mirror the eval key helper

## Context

`.eval/lib/key-from-opencode-config.sh` derives the EnMaaS key the nightly
eval needs from the org secret `OPENCODE_CONFIG_CONTENT`. The canonical
copy is unbound-force/unbound-force `.eval/lib/key-from-opencode-config.sh`;
this repo last mirrored it at `e967182` (`eval-jsonc-key`). Review of PR #41
filed two defects against that copy — #44: the parse steps discard stderr
(hiding "command not found"), so a missing bun or jq was reported as a bad
`OPENCODE_CONFIG_CONTENT`; #43: the header cited `design.md D3, EV-FR-007`,
which resolve only in unbound-force — both to be fixed upstream first, then
mirrored. Both are fixed in unbound-force/unbound-force#1709, merged as
`2fa2489fde0eab83cd5840fa60b0ca344a6baf55`. This change re-mirrors the
helper and records the re-sync: it documents work already on the branch,
and changes no source code of its own.

## Goals / Non-Goals

### Goals

- Re-mirror the helper byte for byte from the pinned upstream commit, and
  record how byte identity is verified and rolled back.
- Record the tools-before-parse ordering that fixes #44 while preserving
  the stderr-suppression key-leak contract.
- Close out the two follow-ups the predecessor's record (`eval-jsonc-key`)
  carried against this mirror: #43 and #44.
- State the missing-tool case in the `reviewer` capability's key-extraction
  requirement instead of assuming it.

### Non-Goals

- Changing what the helper extracts or what the nightly does with the key
  — the successful path is unchanged; only error messages move.
- Amending the helper's wording further (the "is not installed" phrasing
  under Risks): a mirror carries upstream's text; wording changes go there
  first.

## Decisions

**Mirror byte for byte from a pinned commit.** The helper is copied
verbatim from unbound-force/unbound-force@`2fa2489f` rather than edited in
place: the canonical copy lives upstream — the header itself says "change
it there first and copy it back" — and a local edit would fork the mirror
and break that contract. Byte identity is verified by comparing the git
blob hash of this repo's copy against upstream's at the pinned commit
(both `6915af2fcacaa3597d86ba3c13a7f355ba30d3b4`). Rollback: revert to the
`e967182` mirror — the pre-#44 behaviour, where a missing tool is
misreported as a bad secret; that state is what this record documents as
defective. Validated by the two missing-tool regression checks
(`scripts/test-review.sh`), which fail on the `e967182` copy and pass on
this one.

**Check for the tools before the first suppressed parse.** The bun/jq
`command -v` loop sits above the first `2>/dev/null` parse step. Parse
stderr is suppressed because bun's parse errors quote the offending text —
which is the config and could hold the key; that suppression is the
key-leak contract and it stays. But suppression also hides "command not
found", so with the checks below the parses, a missing tool surfaced as
`OPENCODE_CONFIG_CONTENT is not an opencode JSON or JSONC config` — the
#44 misdiagnosis, blaming the secret for a broken toolchain. Preflight
first preserves the suppression while naming the actual problem:
`$tool is not installed; it is needed to read OPENCODE_CONFIG_CONTENT`.
Rollback: drop the loop; missing tools return to being misreported as a
bad config. Validated by the regression checks: for each of bun and jq, a
PATH that lacks only that tool must yield the tool-naming failure and must
never print the key.

**Errors name the problem, never the secret.** Every failure path prints
a sentence naming the missing tool or the shape of the config and exits 1;
nothing from `OPENCODE_CONFIG_CONTENT` is echoed. The config reaches bun
and jq through stdin only — the jq program is a fixed string in the
script, so no config content reaches argv or the process table. This
carries the predecessor's Security-by-Default posture into the
missing-tool case it could not diagnose.

## Risks / Trade-offs

**No parse diagnostics, by design.** Suppressing parse stderr means a
genuinely corrupted config is reported only as "is not an opencode JSON
or JSONC config", without bun's line-and-column detail. Surfacing that
detail would print the offending text, which can hold the key. The
trade-off is accepted — the same one `eval-jsonc-key` recorded — and the
regression check asserts the no-leak half explicitly.

**"is not installed" describes PATH, not installation.** `command -v`
tests PATH lookup and executability, not installation: a tool present on
disk but off PATH (mis-set PATH, broken symlink) gets an install prompt
when the fix is the PATH. The message names the right tool and fails
fast, and the common CI case — a genuinely absent tool — is diagnosed
correctly; the delta's scenario phrases the condition as "no bun or no jq
on PATH". Fixing the wording upstream and re-mirroring is recorded as a
PR-review follow-up; a mirror carries upstream's text.

**The mirror can drift.** Upstream may change its copy after `2fa2489f`;
this repo keeps the pinned mirror until someone deliberately re-syncs
(the header's "change it there first" rule). Drift is visible — the
blob-hash comparison against the pinned commit no longer matches — but
nothing here enforces it. A drift check in CI is out of scope for a
one-file mirror.

## Coverage strategy

The record documents validation already run on the head being merged:

- **Byte identity** (task 1.1): the copy's git blob hash equals
  unbound-force/unbound-force@`2fa2489f`'s
  `.eval/lib/key-from-opencode-config.sh`
  (`6915af2fcacaa3597d86ba3c13a7f355ba30d3b4` on both sides).
- **Missing-tool regressions** (`scripts/test-review.sh`, task 1.2): for
  each of bun and jq, a PATH that lacks only that tool makes the helper
  name it (`^$tool is not installed`) and print nothing from the config;
  both checks fail on the `e967182` copy the mirror replaces.
- **Pre-existing helper checks** (`scripts/test-review.sh`): the helper
  reads a JSONC opencode config and rejects a broken one without printing
  it — both still pass against the new copy.
- **Static checks**: `shellcheck` over `.eval/`.
- **CI on the documented head**: the `test` and `Name guard` checks are
  green on the head this record documents,
  `6dfb7f8d230af78d138bcf1a2e760a5a98c4f430`: `test` in CI run
  51414625289, `Name guard` in run 51414624881.
