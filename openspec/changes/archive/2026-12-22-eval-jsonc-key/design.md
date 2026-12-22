# Design: Evals read the JSONC org secret (retroactive hotfix record)

## Context

The first nightly run (48540138832) died with
`OPENCODE_CONFIG_CONTENT is not an opencode JSON config`: the org secret is
JSONC — comments, trailing commas — which opencode accepts and `jq` does
not. The upstream project hit the same failure and fixed its own copy of the
helper (`unbound-force/unbound-force` at `e967182`), after bump-bot had
copied the helper from it (`reviewer-evals/proposal.md`). This branch's
repair mirrors that fix byte-identically and was shipped as a hotfix; this
record documents it retroactively, per the review finding on PR #41 and the
hotfix path's retroactive-documentation rule.

## Goals / Non-Goals

### Goals

- Read the org secret as written — JSONC — without asking anyone to rewrite
  the secret.
- Keep the key-leak contract: never echo the secret, never hand the raw
  secret to `jq`.
- Single-source bun provisioning behind the manifest's pins.

### Non-Goals

- Changing the reviewer, fixtures, or assertions — the evals' checks are
  untouched (out of scope for a repair that only unblocks reading the key).
- Digest-hardening the manifest's name-addressed exact pins (actionlint,
  bun, shellcheck, yq): a manifest-wide initiative, recorded as PR-review
  follow-up, not a side effect of this repair.
- Supporting config formats beyond what opencode accepts (JSON and JSONC).

## Decisions

**JSONC via bun, parse-stderr to /dev/null.** The helper normalizes the
secret with `Bun.JSONC.parse` before any `jq` read, the same conversion
opencode performs. bun's parse errors quote the offending input — which is
the secret — so the stderr is discarded; the run fails with a message that
blames the config and prints nothing of it. The cost, no parse diagnostic,
is accepted to keep the key un-echoed, and both regression checks
(`scripts/test-review.sh`) lock the contract in: JSONC in, key out; broken
config, no leak. bun was already a hard requirement of the evals
(`.eval/run.sh:47`), so the conversion adds no new runtime dependency.

**bun under mise, not setup-bun.** The eval job now gets bun from mise
behind the SHA-pinned `jdx/mise-action` — the same provisioning `ci.yml:20`
already used — and drops `oven-sh/setup-bun@0c5077e` from the job that holds
the org secret: the pin is single-sourced in `mise.toml` (`bun = "1.4.4"`,
matching the manifest's existing exact-pin style) and the secret-holding job
runs one fewer third-party action. The version does not change — both jobs
already ran bun 1.4.4. Rollback: restore the previous SHA-pinned `setup-bun`
step. Validation: the regression checks and green CI run 48542072378 on the
documented head.

**Mirror provenance pinned.** The helper is byte-identical to
`unbound-force/unbound-force@e967182`. `reviewer-evals/proposal.md` recorded
"copied from uf" without a commit pin; this record corrects that, so the
next drift between the two helpers is a visible diff against a named commit
rather than a silent divergence.

## Risks / Trade-offs

**Missing-bun diagnostics conflate with bad-config blame.** If bun is absent
(exit 127), the guard reports the same "not an opencode JSON or JSONC
config" message, and the `2>/dev/null` that protects the key also discards
the shell's "command not found" — a misleading first debugging turn in the
unattended nightly. Bounded: both consuming workflows provision bun through
the same SHA-pinned mise-action. Recorded as PR-review follow-up
(`command -v bun` preflight).

**Name-addressed bun pin.** `bun = "1.4.4"` pins by name and version, which
the constitution treats as insufficient for binaries fetched outside a
package manager's built-in verification. Parity, not regression — the
removed `setup-bun` step resolved bun by version identically — and the entry
matches the manifest's existing pin style. Digest hardening is recorded as
PR-review follow-up.

**Parse failures print nothing.** The accepted cost of the key-leak
contract above; the regression check asserts the no-leak half explicitly.

**Dangling in-repo reference in the helper.** The helper's header comment
cites upstream-only spec identifiers; this record's delta under
`specs/reviewer/` gives the JSONC key contract a local, stable anchor in
this repo. Recorded as PR-review follow-up (the comment text is part of the
byte-identical mirror and is not amended here).

## Coverage strategy

- Regression check: helper reads a JSONC config and yields the key.
- Regression check: helper rejects a broken config without printing it.
- `shellcheck` over `.eval/`.
- CI run 48542072378 green on the head this record documents.
